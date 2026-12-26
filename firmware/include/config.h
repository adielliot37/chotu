#pragma once

#include <Arduino.h>

#define FW_VERSION "0.2.0"

// ASSUMED wiring: push button between D1 and GND. Change to match the board.
#define PIN_BUTTON D1
#define BUTTON_DEBOUNCE_MS 30
#define HELP_HOLD_MS 3000

// One short press listens for this long.
#define LISTEN_MS 10000

// 16 bit mono, 10 ms per packet.
#define SAMPLE_RATE 8000
#define FRAME_SAMPLES 80

#define BATTERY_CHECK_MS 60000
#define BATTERY_LOW_PERCENT 20

#define EVENT_QUEUE_MAX 64
#define EVENT_RETRY_MS 2000

// Open for bring-up. Use SECMODE_ENC_NO_MITM to require pairing before real use.
#define BLE_SECURITY SECMODE_OPEN
