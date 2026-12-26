#pragma once

#include "config.h"

namespace mic {

void start();
// Fills one frame of FRAME_SAMPLES when it is due.
bool read(int16_t *out);

}  // namespace mic
