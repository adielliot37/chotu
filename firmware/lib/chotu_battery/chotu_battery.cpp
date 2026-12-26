#include "chotu_battery.h"

// PIN_VBAT and VBAT_ENABLE come from the board package.
// The board divides battery voltage with 1M and 510k resistors.

namespace battery {

void begin() {
  // Keep this low. High while charging can put too much voltage on PIN_VBAT.
  pinMode(VBAT_ENABLE, OUTPUT);
  digitalWrite(VBAT_ENABLE, LOW);
  analogReference(AR_INTERNAL_3_0);
  analogReadResolution(12);
}

uint8_t percent() {
  float volts = analogRead(PIN_VBAT) * 3.0f / 4096 * 1510 / 510;
  return constrain((volts - 3.3f) / (4.2f - 3.3f) * 100, 0.0f, 100.0f);
}

}  // namespace battery
