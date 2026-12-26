#pragma once

#include "config.h"

enum class Press { None, Short, Hold };

namespace button {

void begin();
// Short: released before HELP_HOLD_MS. Hold: fires once while still held.
Press update();

}  // namespace button
