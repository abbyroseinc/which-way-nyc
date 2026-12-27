# Security and privacy
- Static files only. No server, accounts, cookies, analytics, ads or API keys.
- Content Security Policy: scripts only from this site; network only to MTA's feeds and NYC's address search.
- Feed text, addresses, shared links and notes are treated as untrusted and escaped or checked before display.
- Trips, notes and photos stay in the browser. Photos are redrawn before saving, which drops location data.
- A shared trip is stored inside its link. Anyone with the link can see that trip until it ends.
- The build uses pinned actions, read-only repo access, and keeps the last good data if a source fails.
Do not commit keys. Live NJ Transit and live bus data need private keys and must go through a server, never this app.

## Added with the family trip update
- Weather asks for one fixed Midtown square, never your position. Citi Bike is contacted only when you open bikes.
- Station photos are redrawn before saving, so location and camera details are gone. They stay on the phone.
- "Trip home" stores a station and a number of minutes, never a street address.
- `server/` keeps the NJ Transit and MTA bus keys as Cloudflare secrets. It accepts only this app's address and only well-formed station and stop codes, limits requests, and never returns source errors.
- The iPhone app opens only this site inside the app, checks every field of the trip it is handed, and contacts only the MTA's public elevator list.
