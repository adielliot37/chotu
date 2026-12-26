#pragma once

#include "config.h"

enum EventType : uint8_t {
  EVENT_HELP = 1,
  EVENT_WAKE = 2,
  EVENT_BATTERY_LOW = 3,
};

enum TimeKind : uint8_t {
  TIME_UPTIME = 0,   // seconds since this boot, clock not set yet
  TIME_UNIX = 1,     // real time
  TIME_UNKNOWN = 2,  // from an earlier boot, clock was never set
};

// Sent to the app as is, little endian, 12 bytes.
struct __attribute__((packed)) Event {
  uint32_t seq;
  uint32_t time;
  uint8_t type;
  uint8_t value;
  uint8_t timeKind;
  uint8_t reserved;
};

// Events wait here, in RAM and flash, until the app confirms them.
// Call only from the main loop, not from BLE callbacks.
class EventQueue {
 public:
  void begin();
  void add(EventType type, uint8_t value = 0);
  void setTime(uint32_t unixTime);
  void ack(uint32_t seq);

  bool timeSet() const { return timeSet_; }
  int count() const { return count_; }
  const Event &front() const { return events_[0]; }
  bool hasHelp() const;

 private:
  void removeAt(int index);
  void load();
  void save();

  Event events_[EVENT_QUEUE_MAX];
  int count_ = 0;
  uint32_t nextSeq_ = 1;
  uint32_t bootUnix_ = 0;
  bool timeSet_ = false;
};
