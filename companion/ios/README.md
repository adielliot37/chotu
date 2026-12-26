# Chotu for iPhone

SwiftUI app for the family, iOS 16 and later. Not built in Xcode yet.

Screens: device status, family contacts, medicine schedule, help alerts, settings.

Works in code: demo mode, contacts and medicines saved on the phone, pendant status over BLE, help presses and low battery synced from the pendant.

Stubs:
- Pendant audio is not received
- Help presses are only listed in the app. Nobody is called or messaged
- Sync needs the app open. There is no background Bluetooth yet
- Calls and medicine reminders are not connected
- Wake word is saved on the phone, not sent to the pendant

## Build

Needs a Mac with Xcode.

```
brew install xcodegen
cd companion/ios
xcodegen
open Chotu.xcodeproj
```

1. In Signing & Capabilities, pick your team and change the bundle ID from `com.example.chotu` to your own.
2. Connect the iPhone and turn on Developer Mode in Settings > Privacy & Security.
3. Pick the iPhone as the target and press Run.
4. If iOS blocks the app, trust your certificate in Settings > General > VPN & Device Management.

A free Apple ID works for this, but the app expires after 7 days. TestFlight needs a paid Apple Developer account.

The app opens in demo mode. Turn it off in Settings to look for a real pendant. BLE does not work in the simulator.
