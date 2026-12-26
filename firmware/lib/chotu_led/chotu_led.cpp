#include "chotu_led.h"

// The onboard LED is active low.
static void set(bool red, bool green, bool blue) {
  digitalWrite(LED_RED, red ? LOW : HIGH);
  digitalWrite(LED_GREEN, green ? LOW : HIGH);
  digitalWrite(LED_BLUE, blue ? LOW : HIGH);
}

namespace led {

void begin() {
  pinMode(LED_RED, OUTPUT);
  pinMode(LED_GREEN, OUTPUT);
  pinMode(LED_BLUE, OUTPUT);
  set(false, false, false);
}

void update(bool helpWaiting, bool listening, bool connected) {
  uint32_t now = millis();
  bool shortBlink = now % 3000 < 30;
  if (helpWaiting) {
    set(now % 400 < 200, false, false);
  } else if (listening) {
    set(true, false, false);
  } else if (connected) {
    set(false, shortBlink, false);
  } else {
    set(false, false, shortBlink);
  }
}

}  // namespace led
