// Small private server for live NJ Transit trains and NYC buses. Runs free on Cloudflare Workers.
// It keeps the keys secret, answers only this app, and stores each answer briefly so the sources are never hit directly by phones.
const APP = 'https://abbyroseinc.github.io';
const HEAD = { 'content-type': 'application/json', 'access-control-allow-origin': APP, vary: 'Origin', 'x-content-type-options': 'nosniff', 'cache-control': 'public, max-age=30' };
const say = (o, status = 200) => new Response(JSON.stringify(o), { status, headers: status === 200 ? HEAD : { ...HEAD, 'cache-control': 'no-store' } });
const NJT = 'https://raildata.njtransit.com/api/TrainData/';

async function post(name, fields) {
  const body = new FormData();
  for (const [k, v] of Object.entries(fields)) body.append(k, v);
  const r = await fetch(NJT + name, { method: 'POST', body, signal: AbortSignal.timeout(9000) });
  if (!r.ok) throw new Error('source ' + r.status);
  return r.json();
}
// NJ Transit allows few logins a day, so one login is kept and reused
async function token(env, fresh) {
  if (!fresh) { const t = await env.STORE.get('token'); if (t) return t; }
  const last = +(await env.STORE.get('login') || 0);
  if (Date.now() - last < 3 * 3600e3) throw new Error('login wait');
  await env.STORE.put('login', String(Date.now()));
  const j = await post('getToken', { username: env.NJT_USER, password: env.NJT_PASS });
  if (!j.UserToken) throw new Error('login refused');
  await env.STORE.put('token', j.UserToken, { expirationTtl: 20 * 3600 });
  return j.UserToken;
}
// "27-Dec-2026 08:14:00 AM" on the New York clock -> seconds
export function nyTime(s) {
  const m = /^(\d{1,2})-(\w{3})-(\d{4}) (\d{1,2}):(\d{2}):(\d{2}) (AM|PM)$/.exec(s || '');
  if (!m) return 0;
  const mo = 'JanFebMarAprMayJunJulAugSepOctNovDec'.indexOf(m[2]) / 3;
  const want = Date.UTC(+m[3], mo, +m[1], (+m[4] % 12) + (m[7] === 'PM' ? 12 : 0), +m[5], +m[6]);
  const off = t => { const p = Object.fromEntries(new Intl.DateTimeFormat('en-US', { timeZone: 'America/New_York', hourCycle: 'h23', year: 'numeric', month: 'numeric', day: 'numeric', hour: 'numeric', minute: 'numeric', second: 'numeric' }).formatToParts(t).map(x => [x.type, +x.value])); return Date.UTC(p.year, p.month - 1, p.day, p.hour, p.minute, p.second) - t; };
  let t = want - off(want); t = want - off(t);
  return t / 1000;
}
async function trains(code, env) {
  let j;
  try { j = await post('getTrainSchedule19Rec', { token: await token(env), station: code }); if (!Array.isArray(j.ITEMS)) throw new Error('no items'); }
  catch (e) { if (String(e.message).startsWith('login')) throw e; j = await post('getTrainSchedule19Rec', { token: await token(env, true), station: code }); }
  return (j.ITEMS || []).map(x => ({ t: nyTime(x.SCHED_DEP_DATE), late: parseInt(x.SEC_LATE) || 0, trk: String(x.TRACK || '').trim().slice(0, 4), s: String(x.STATUS || '').trim().slice(0, 40), no: String(x.TRAIN_ID || '').slice(0, 8) })).filter(x => x.t);
}
async function buses(id, env) {
  const u = new URL('https://bustime.mta.info/api/siri/stop-monitoring.json');
  u.search = new URLSearchParams({ key: env.MTA_BUS_KEY, version: '2', OperatorRef: 'MTA', MonitoringRef: id, MaximumStopVisits: '20', StopMonitoringDetailLevel: 'minimum' });
  const r = await fetch(u, { signal: AbortSignal.timeout(9000) });
  if (!r.ok) throw new Error('source ' + r.status);
  const v = (await r.json()).Siri?.ServiceDelivery?.StopMonitoringDelivery?.[0]?.MonitoredStopVisit || [];
  return v.map(x => { const j = x.MonitoredVehicleJourney || {}, c = j.MonitoredCall || {}, n = j.PublishedLineName; return { r: String(Array.isArray(n) ? n[0] : n || '').slice(0, 12), t: Math.round(Date.parse(c.ExpectedArrivalTime || c.ExpectedDepartureTime || c.AimedArrivalTime || '') / 1000) || 0 }; }).filter(x => x.t);
}
export default {
  async fetch(req, env, ctx) {
    if (req.method !== 'GET') return say({ error: 'GET only' }, 405);
    if (req.headers.get('origin') !== APP) return say({ error: 'not allowed' }, 403);
    const p = new URL(req.url).pathname, n = /^\/njt\/([A-Z0-9]{2})$/.exec(p), b = /^\/bus\/(\d{6})$/.exec(p);
    if (!n && !b) return say({ error: 'not found' }, 404);
    if (env.LIMIT) { const { success } = await env.LIMIT.limit({ key: req.headers.get('cf-connecting-ip') || 'x' }); if (!success) return say({ error: 'too many requests' }, 429); }
    const key = new Request('https://cache.local' + p), hit = await caches.default.match(key);
    if (hit) return hit;
    try {
      const r = say({ at: Math.round(Date.now() / 1000), items: n ? await trains(n[1], env) : await buses(b[1], env) });
      ctx.waitUntil(caches.default.put(key, r.clone()));
      return r;
    } catch { return say({ error: 'source not answering' }, 502); }   // never pass on source errors, they can hold the key
  },
};
