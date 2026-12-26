#pragma once

#include "chotu_events.h"
#include "config.h"

namespace ble {

void begin();
bool connected();

void setBattery(uint8_t percent);
void setListening(bool listening);

// True when the app wants audio and the link can carry a full packet.
bool audioReady();
void sendAudio(const int16_t *samples);

bool eventsReady();
bool sendEvent(const Event &event);

// Values written by the app. Each returns true once per write.
bool takeAck(uint32_t &seq);
bool takeTime(uint32_t &unixTime);

}  // namespace ble
