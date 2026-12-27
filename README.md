# Which way NYC
Offline NYC subway navigator, with NJ Transit rail and city buses by timetable. Elevator-only routes, live elevator outages, live trains, stop countdown, exits, restrooms, playgrounds.

Plain static files in `app/`. No server and no API key.

## Put it online
1. Push to `main`.
2. Settings, Pages, Source: **GitHub Actions**.
3. The workflow publishes the site and rebuilds the timetable every day, so planned changes for the next week are included.
4. Open the link on your phone, Share, Add to Home Screen. Open once with signal.

Local test: `cd app && python3 -m http.server 8000`

## Data
MTA GTFS + GTFS-realtime, elevator status, data.ny.gov stations, entrances and station restrooms, NYC Open Data public restrooms. Platforms, tracks and entrance directions © OpenStreetMap contributors, ODbL. Follow the station sign if it disagrees.

NJ Transit timetable: NJ TRANSIT. Address search: NYC Planning GeoSearch. Playgrounds: NYC Parks. Outlines: NYC Open Data and US Census. Not made or endorsed by MTA or NJ TRANSIT.
