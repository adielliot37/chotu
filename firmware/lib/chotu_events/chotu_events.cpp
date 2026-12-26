#include "chotu_events.h"

#include <Adafruit_LittleFS.h>
#include <InternalFileSystem.h>

using namespace Adafruit_LittleFS_Namespace;

static const char QUEUE_FILE[] = "/events.bin";
static const char TEMP_FILE[] = "/events.tmp";
static const uint32_t MAGIC = 0x43485431;

struct Header {
  uint32_t magic;
  uint32_t nextSeq;
  uint32_t count;
};

void EventQueue::begin() {
  InternalFS.begin();
  load();
}

void EventQueue::add(EventType type, uint8_t value) {
  if (count_ == EVENT_QUEUE_MAX) {
    // Full: drop the oldest event that is not a help press.
    int index = 0;
    while (index < count_ && events_[index].type == EVENT_HELP) index++;
    removeAt(index < count_ ? index : 0);
  }

  uint32_t uptime = millis() / 1000;
  Event &event = events_[count_++];
  event.seq = nextSeq_++;
  event.time = timeSet_ ? bootUnix_ + uptime : uptime;
  event.type = type;
  event.value = value;
  event.timeKind = timeSet_ ? TIME_UNIX : TIME_UPTIME;
  event.reserved = 0;
  save();
}

void EventQueue::setTime(uint32_t unixTime) {
  bootUnix_ = unixTime - millis() / 1000;
  timeSet_ = true;

  bool changed = false;
  for (int i = 0; i < count_; i++) {
    if (events_[i].timeKind != TIME_UPTIME) continue;
    events_[i].time += bootUnix_;
    events_[i].timeKind = TIME_UNIX;
    changed = true;
  }
  if (changed) save();
}

void EventQueue::ack(uint32_t seq) {
  if (count_ == 0 || events_[0].seq != seq) return;
  removeAt(0);
  // Saves flash writes. After a power cut the app may see an event twice.
  if (count_ == 0) save();
}

bool EventQueue::hasHelp() const {
  for (int i = 0; i < count_; i++) {
    if (events_[i].type == EVENT_HELP) return true;
  }
  return false;
}

void EventQueue::removeAt(int index) {
  count_--;
  memmove(&events_[index], &events_[index + 1], (count_ - index) * sizeof(Event));
}

void EventQueue::load() {
  File file(InternalFS);
  if (!file.open(QUEUE_FILE, FILE_O_READ)) return;

  Header header;
  bool ok = file.read(&header, sizeof(header)) == (int)sizeof(header) &&
            header.magic == MAGIC && header.count <= EVENT_QUEUE_MAX;
  if (ok) {
    nextSeq_ = header.nextSeq;
    int size = header.count * sizeof(Event);
    if (file.read(events_, size) == size) count_ = header.count;
  }
  file.close();

  for (int i = 0; i < count_; i++) {
    if (events_[i].timeKind == TIME_UPTIME) events_[i].timeKind = TIME_UNKNOWN;
  }
}

void EventQueue::save() {
  // Write a new file, then swap, so a power cut cannot lose the old one.
  InternalFS.remove(TEMP_FILE);
  File file(InternalFS);
  if (!file.open(TEMP_FILE, FILE_O_WRITE)) {
    Serial.println("events: flash open failed");
    return;
  }
  Header header = {MAGIC, nextSeq_, (uint32_t)count_};
  size_t size = count_ * sizeof(Event);
  bool ok = file.write((const uint8_t *)&header, sizeof(header)) == sizeof(header);
  if (size > 0) ok = ok && file.write((const uint8_t *)events_, size) == size;
  file.close();

  if (!ok || !InternalFS.rename(TEMP_FILE, QUEUE_FILE)) {
    Serial.println("events: flash save failed");
  }
}
