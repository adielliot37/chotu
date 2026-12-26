#pragma once

#include "config.h"

namespace battery {

void begin();
// Rough estimate from voltage, not calibrated.
uint8_t percent();

}  // namespace battery
