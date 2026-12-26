# Firmware

Custom firmware for the Seeed XIAO nRF52840. Source is in `chotu/chotu.ino`.

Not compiled or flashed yet.

## What v0.1 does

- Advertises over BLE as `Chotu`
- Switch between D1 and GND: closed means listening
- LED: blue blink = waiting for phone, green = connected, red = listening
- Streams audio packets over BLE while listening

Stubs:
- Mic: sends a 200 Hz test tone, not real audio
- Battery: always reports 100%

Not in v0.1: wake word, BLE pairing or encryption. Add encryption before real audio goes over the air.

## BLE

| What | UUID |
|---|---|
| Service | `C4070001-5E0A-4B1D-9C3E-2F6A7B8C9D00` |
| Audio (notify) | `C4070002-5E0A-4B1D-9C3E-2F6A7B8C9D00` |
| State, 1 = listening (read, notify) | `C4070003-5E0A-4B1D-9C3E-2F6A7B8C9D00` |
| Battery | standard `180F` / `2A19` |
| Firmware version | standard `180A` / `2A26` |

Audio packet, 162 bytes: 2 byte sequence number, then 80 samples. 16 bit little endian mono, 8 kHz. Needs an MTU of 165 or more.

## Build and flash (COM7)

Install [arduino-cli](https://arduino.github.io/arduino-cli/), then from the repo root in PowerShell:

```
$url = "https://files.seeedstudio.com/arduino/package_seeeduino_boards_index.json"
arduino-cli core update-index --additional-urls $url
arduino-cli core install Seeeduino:nrf52 --additional-urls $url
arduino-cli compile --fqbn Seeeduino:nrf52:xiaonRF52840 firmware/chotu
arduino-cli upload -p COM7 --fqbn Seeeduino:nrf52:xiaonRF52840 firmware/chotu
```

If the board name is rejected, run `arduino-cli board listall xiao` and use the nRF52840 entry that starts with `Seeeduino:nrf52`. The Sense board has its own entry.

If upload fails, double tap reset and check the port with `arduino-cli board list`. It can change in bootloader mode.
