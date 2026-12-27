# Live NJ Transit and bus times

Off until you do this. The keys live only in Cloudflare, never in this repo or in the app.

1. **NJ Transit:** register at https://developer.njtransit.com/registration/login. Read the terms. They say the data is a public service and not to be relied on for commercial purposes, so check with NJ Transit before charging money for an app that uses it.
2. **MTA buses:** ask for a Bus Time key from https://www.mta.info/developers.
3. **Cloudflare:** make a free account, then in this folder run `npx wrangler login` and `npx wrangler kv namespace create STORE`. Paste the id into `wrangler.toml`.
4. Add the secrets. Each command asks you to type the value, so it is never saved in a file:
   `npx wrangler secret put NJT_USER`, `npx wrangler secret put NJT_PASS`, `npx wrangler secret put MTA_BUS_KEY`
5. `npx wrangler deploy`. It prints an address.
6. From the repo folder: `bash server/connect.sh https://THE-ADDRESS`, then commit and push.

Never put the keys in an issue, a commit or a chat. If one leaks, change it at NJ Transit or MTA and run step 4 again.

What it protects: answers only this app's address, checks every request, limits each phone to 60 requests a minute, stores answers for 30 seconds, logs nothing, and never passes on error text.
