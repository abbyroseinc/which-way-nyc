# iPhone app

The same app, plus what a web page can't do: "get off" alerts with the phone locked, the live trip on the Lock Screen and Dynamic Island, and a buzz on your Apple Watch.

- **Alerts** are set from the predicted times when your train leaves, so they work in a tunnel. If the train is held with no signal, the alert can come early.
- **Apple Watch** needs no separate app. iPhone alerts go to the Watch with a buzz when the phone is locked and the Watch is on.
- **Broken elevator alerts** are checked in the background during a trip. iOS decides how often, so they can be late or skipped.

## Put it on your iPhone
You need a Mac with Xcode.
1. `brew install xcodegen`, then `cd ios && xcodegen generate && open WhichWay.xcodeproj`
2. In Signing, pick your team for both targets, WhichWay and WhichWayLive. If the name is taken, change `io.github.abbyroseinc.whichway` in all files here.
3. Plug in the iPhone and press Run.

A free Apple ID works, but the app stops opening after 7 days and must be run again. The $99 a year Apple Developer Program removes that and allows TestFlight.
