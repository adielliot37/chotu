#pragma once

#include "config.h"

namespace power {

// The CPU sleeps inside delay(). The pendant never fully switches off,
// so the help button always works.
inline void idle(bool busy) {
  delay(busy ? 1 : 10);
}

}  // namespace power
