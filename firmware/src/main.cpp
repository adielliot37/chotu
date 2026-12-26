// Chotu pendant firmware for Seeed XIAO nRF52840.

#include <Adafruit_TinyUSB.h>
#include <Arduino.h>

#include "chotu_battery.h"
#include "chotu_ble.h"
#include "chotu_button.h"
#include "chotu_events.h"
#include "chotu_led.h"
#include "chotu_mic.h"
#include "chotu_power.h"
#include "config.h"

static EventQueue events;

static bool listening = false;
static uint32_t listenStartMs = 0;

static void setListening(bool on) {
  listening = on;
  listenStartMs = millis();
  if (on) mic::start();
  ble::setListening(on);
}

static void updateButton() {
  switch (button::update()) {
    case Press::Short:
      events.add(EVENT_WAKE);
      setListening(true);
      break;
    case Press::Hold:
      events.add(EVENT_HELP);
      break;
    case Press::None:
      break;
  }
  if (listening && millis() - listenStartMs >= LISTEN_MS) setListening(false);
}

static void updateAudio() {
  int16_t frame[FRAME_SAMPLES];
  if (listening && mic::read(frame) && ble::audioReady()) ble::sendAudio(frame);
}

static void updateBattery(bool force = false) {
  static uint32_t lastMs = 0;
  static bool lowReported = false;
  if (!force && millis() - lastMs < BATTERY_CHECK_MS) return;
  lastMs = millis();

  uint8_t percent = battery::percent();
  ble::setBattery(percent);

  bool low = percent <= BATTERY_LOW_PERCENT;
  if (low && !lowReported) {
    events.add(EVENT_BATTERY_LOW, percent);
    lowReported = true;
  } else if (percent > BATTERY_LOW_PERCENT + 10) {
    lowReported = false;
  }
}

// Sends one event at a time and repeats it until the app confirms it.
static void syncEvents() {
  static uint32_t sentSeq = 0;
  static uint32_t sentMs = 0;

  uint32_t value;
  if (ble::takeTime(value)) events.setTime(value);
  if (ble::takeAck(value)) events.ack(value);

  if (!ble::eventsReady() || !events.timeSet() || events.count() == 0) return;
  const Event &event = events.front();
  if (event.seq == sentSeq && millis() - sentMs < EVENT_RETRY_MS) return;
  if (ble::sendEvent(event)) {
    sentSeq = event.seq;
    sentMs = millis();
  }
}

void setup() {
  Serial.begin(115200);
  led::begin();
  button::begin();
  battery::begin();
  ble::begin();
  events.begin();
  updateBattery(true);
}

void loop() {
  updateButton();
  updateAudio();
  updateBattery();
  syncEvents();
  led::update(events.hasHelp(), listening, ble::connected());
  power::idle(listening);
}
