#include "chotu_button.h"

static bool lastReading = false;
static bool pressed = false;
// Starts true so a button already held at boot does not count as a press.
static bool handled = true;
static uint32_t changedMs = 0;
static uint32_t pressedMs = 0;

namespace button {

void begin() {
  pinMode(PIN_BUTTON, INPUT_PULLUP);
  delay(1);
  lastReading = pressed = digitalRead(PIN_BUTTON) == LOW;
}

Press update() {
  uint32_t now = millis();
  bool reading = digitalRead(PIN_BUTTON) == LOW;
  if (reading != lastReading) {
    lastReading = reading;
    changedMs = now;
  }

  if (reading != pressed && now - changedMs >= BUTTON_DEBOUNCE_MS) {
    pressed = reading;
    if (pressed) {
      pressedMs = now;
      handled = false;
    } else if (!handled) {
      handled = true;
      return Press::Short;
    }
  }

  if (pressed && !handled && now - pressedMs >= HELP_HOLD_MS) {
    handled = true;
    return Press::Hold;
  }
  return Press::None;
}

}  // namespace button
