# Firmware research

DRAFT. Web access was not available when this was written. The product notes are from memory and have no sources yet. Check each one, and every licence, before quoting it. No code was copied.

## Similar products (to verify)

| Product | What we recall | Source and licence |
|---|---|---|
| Omi (Based Hardware) | nRF52840 pendant on Zephyr. Opus compressed audio over BLE notifications, a characteristic that tells the app which codec is used, standard battery service. Some versions have a button and store audio offline | Open source, MIT as we recall |
| Limitless | Pendant that records on the device and syncs to the app later | Firmware not public as far as we know |
| Bee | Wearable that streams to a phone app, with a mute button | Firmware not public as far as we know |
| Seeed and Adafruit nRF52840 examples | Small sketches for BLE, mic and battery | Check each repo |

## What Chotu must have

1. Help button that works without a phone and is never lost
2. Real mic audio, compressed for BLE
3. Offline events with times, synced when the app connects
4. Encrypted BLE, paired to one family phone
5. Battery level and low battery warning
6. Clear LED feedback for listening and help
7. Firmware update over BLE
8. Wake word "Chotu"

## Gaps in our firmware v0.2

| Gap | Now |
|---|---|
| Mic | Test tone only |
| Compression | Raw 8 kHz, 16 KB per second |
| Offline audio | None. Raw audio would fill the chip's 256 KB RAM in about 16 seconds |
| Security | BLE is open |
| Wake word | Button only |
| Updates | USB only |
| Battery life | Not measured |

Order to fix: mic, pairing, compression, battery life, wake word, updates over BLE.
