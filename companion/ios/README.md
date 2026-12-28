# Chotu for iPhone

SwiftUI app for the family, iOS 16 and later. Built with Xcode 26.3 and run on an iPhone 15.

Screens: home with pendant status and today's medicine, family, medicine, alerts, settings.

Tested with the pendant: connecting, firmware version, and one help alert per 3 second hold, with the app open and in the background.

Written, not all tested: demo mode, tap to call, daily medicine reminders, marking medicines taken and alerts done, test notification, contacts and medicines saved on the phone, pendant status over BLE, help presses and low battery synced from the pendant and shown as notifications on this phone, including in the background.

Stubs:
- Pendant audio is not received
- Help presses only reach this phone. Nobody else is called or messaged
- If you swipe the app away, sync stops until it is opened again
- Calls start only when you tap a contact
- Medicine reminders come from this phone, not the pendant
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
