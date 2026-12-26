#pragma once

#include "config.h"

namespace led {

void begin();
void update(bool helpWaiting, bool listening, bool connected);

}  // namespace led
