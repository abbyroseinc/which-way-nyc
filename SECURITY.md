# Security and privacy
- Static files only. No server, accounts, cookies, analytics, ads or API keys.
- Content Security Policy: scripts only from this site; network only to MTA's feeds and NYC's address search.
- Feed text, addresses, shared links and notes are treated as untrusted and escaped or checked before display.
- Trips, notes and photos stay in the browser. Photos are redrawn before saving, which drops location data.
- A shared trip is stored inside its link. Anyone with the link can see that trip until it ends.
- The build uses pinned actions, read-only repo access, and keeps the last good data if a source fails.
Do not commit keys. Live NJ Transit and live bus data need private keys and must go through a server, never this app.
