# Chotu: Har Ghar Ka Chotu

**Demo video:** [watch demo](https://muse.ai/files/1449139094957921/1192264939828895/icvw7l3mdnqz7uauq1bw8gup/chotu-demo.mp4) | [repo copy](docs/chotu-demo.mp4)

![Chotu pendant](docs/pendant.jpg)

![Inside Chotu: XIAO nRF52840, battery, switch](docs/pendant-inside.jpg)

Senior voice helper pendant for India. Grandparents speak Hindi/regional language, no screen, no English, no smartphone skill. Family sets up once.

Wake word: "Chotu", Hindi for small one / grandson. Device is their Chotu, always paas.

## Problem
Crores of seniors in India speak regional language, live alone or family far, cannot use English apps. Grandsons not always around for daily tasks.

## Intents v1
1. Call family member by name
2. Medicine schedule: which tablet, did I take it
3. Help/SOS alert to family

Roadmap: cab help, news/weather, read messages aloud, reminders by voice.

## Hardware (open source)
- Seeed Studio XIAO nRF52840 (BLE)
- Microphone + battery attached, pendant form factor
- No speaker on pendant, phone speaker plays voice reply
- Custom firmware (not Omi stock), BLE audio stream to companion phone app

## Firmware
Custom firmware on nRF52840: wake-word listening, BLE audio streaming, battery/LED status. Open source in this repo.

## Sarvam AI stack
- Saaras STT: Hindi-first, dialect-tolerant, keyterms (Chotu, family names, medicines)
- Bulbul TTS: Hindi voice reply, slow/clear for seniors
- Sarvam translation / language ID for regional languages
- Indus / Sarvam APIs for intent + reply generation

Languages: Hindi first, more Indian languages via Sarvam. Note: Marwadi not directly supported, Hindi closest.

## Architecture
Pendant mic -> BLE -> phone app -> Sarvam Saaras STT -> intent router -> action (call/alert/schedule) -> Sarvam Bulbul TTS -> phone speaker + family alert

## Repo
- `server/` intent router, Sarvam clients, voice demo ([setup](server/README.md))
- `firmware/` pendant firmware ([build and flash](firmware/README.md))
- `companion/ios/` iPhone app ([build](companion/ios/README.md))
- `docs/` [intent reference](docs/intents.md)

## Status
Final demo build, 29 Dec 2026. Live Sarvam loop verified: Hindi question, Saaras text, Bulbul medicine reply. Pendant flashed (firmware 0.2.0), BLE connected to iPhone app, help button alert received on phone and watch. Details:
- Server: Hindi intent router with test cases, Bulbul voice demo, Saaras to Bulbul voice loop, run live on Sarvam. Four Hindi lines (medicine times, call, help, dose taken) worked with one real speaker on a Mac mic. Not yet tried with seniors or in a noisy room.
- Firmware v0.2: BLE, button, LED, battery and offline event storage written. Mic is a stub. Runs on the board. A 3 second hold on the button input, tested with a wire from D1 to GND, reaches the iPhone app as one help alert.
- iPhone app: runs on an iPhone 15. Connects to the pendant and saves help alerts, with the app open and in the background. Alerts stay on that phone, nobody is called yet.
- Next: real mic audio, keyterms, wake word, calls and help alerts.

## Run
Set SARVAM_API_KEY in your environment (never commit it), then run server/voice_loop.py. Firmware and iOS build steps are linked above.

## Open source
MIT. Hardware notes, firmware, companion app and server code in this repo.

Built for Sarvam Year-End Hackathon, 25-30 Dec 2026.
