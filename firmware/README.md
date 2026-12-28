# Firmware

Custom PlatformIO firmware for the Seeed XIAO nRF52840.

v0.2 runs on the board. Tested over BLE from a PC: advertising, connecting, battery, state and device info. Tested with the iPhone app: a 3 second hold sends one help event. The hold was done with a wire from D1 to GND, not a real button. Not tested yet: short press, and events saved while no phone is connected.

## Layout

- `src/main.cpp`: main loop
- `include/config.h`: pins, timings, limits
- `lib/chotu_ble`: BLE services
- `lib/chotu_events`: event queue in RAM and flash
- `lib/chotu_button`, `chotu_led`, `chotu_battery`, `chotu_mic`, `chotu_power`

## How it behaves

- Short press: listen for 10 seconds
- Hold 3 seconds: help
- LED: fast red blink = help not yet saved by the phone, solid red = listening, green blink = connected, blue blink = no phone

It works without a phone. Help, wake and low battery events are saved in flash and sent when the app connects. The queue holds 64 events. When full, it drops the oldest event that is not a help press.

Audio is not stored. It is only streamed while the phone is connected.

Stubs and limits:
- Mic is a stub: it sends a 200 Hz test tone
- Battery percent is a rough estimate, not calibrated. On USB power it jumped between 46 and 94
- Button on D1 to GND is an assumption, see `config.h`. It must be a push button, not a slide switch
- No wake word
- BLE is open. Set `BLE_SECURITY` in `config.h` to require pairing before real use

## BLE

Custom UUIDs are `C407xxxx-5E0A-4B1D-9C3E-2F6A7B8C9D00`. All numbers are little endian.

| xxxx | What | Access |
|---|---|---|
| 0001 | Service | |
| 0002 | Audio: u16 sequence, 80 samples of 16 bit 8 kHz mono | notify |
| 0003 | State: 1 = listening | read, notify |
| 0004 | Event, 12 bytes | notify |
| 0005 | Confirm: u32 sequence of the saved event | write |
| 0006 | Clock: u32 unix time | write |

Battery (`180F`) and device info (`180A`) use the standard services. Audio needs an MTU of 165 or more.

Event: u32 sequence, u32 time, u8 type, u8 value, u8 time kind, u8 reserved.
- Type: 1 help, 2 wake, 3 battery low (value = percent)
- Time kind: 1 unix time, 2 unknown (restarted before the clock was set)

Sync:
1. App writes the clock, then subscribes to events
2. Pendant sends the oldest event
3. App saves it, then writes its sequence number to Confirm
4. Pendant deletes it and sends the next one

With no confirm, the pendant sends the event again after 2 seconds. The app should ignore repeats with the same sequence and time.

## Build and flash (COM7)

```
cd firmware
python -m pip install platformio
python -m platformio run
python -m platformio device list
python -m platformio run -t upload
python -m platformio device monitor
```

Before uploading:
1. Use a USB cable that carries data, plugged straight into the PC
2. Close anything using COM7, such as a serial monitor
3. Check that COM7 is in the device list

If upload fails:
1. Double tap reset. The board restarts in bootloader mode, often on a different port
2. Run `python -m platformio device list` and find the new port
3. Upload to it, for example COM8: `python -m platformio run -t upload --upload-port COM8`
4. Still failing: add `-v` to the upload command and keep the full output

After flashing with no phone near, the LED should give a short blue blink every 3 seconds.

It accepts one connection and stops advertising while connected. If a scan does not find it, check whether a phone nearby is already connected (green blink).
