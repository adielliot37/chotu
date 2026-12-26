#include "chotu_mic.h"

// STUB: a 200 Hz test tone, not real audio. The mic type and pins are not known yet.

static const uint32_t FRAME_US = 1000000UL * FRAME_SAMPLES / SAMPLE_RATE;
static uint32_t nextUs = 0;

namespace mic {

void start() {
  nextUs = micros();
}

bool read(int16_t *out) {
  if ((int32_t)(micros() - nextUs) < 0) return false;
  nextUs += FRAME_US;

  static int phase = 0;
  const int period = SAMPLE_RATE / 200;
  for (int i = 0; i < FRAME_SAMPLES; i++) {
    out[i] = phase < period / 2 ? 2000 : -2000;
    phase = (phase + 1) % period;
  }
  return true;
}

}  // namespace mic
