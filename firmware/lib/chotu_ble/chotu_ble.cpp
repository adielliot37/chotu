#include "chotu_ble.h"

#include <bluefruit.h>

// C407xxxx-5E0A-4B1D-9C3E-2F6A7B8C9D00, least significant byte first.
#define CHOTU_UUID(n) \
  {0x00, 0x9D, 0x8C, 0x7B, 0x6A, 0x2F, 0x3E, 0x9C, 0x1D, 0x4B, 0x0A, 0x5E, n, 0x00, 0x07, 0xC4}

static const uint8_t SERVICE_UUID[16] = CHOTU_UUID(0x01);
static const uint8_t AUDIO_UUID[16] = CHOTU_UUID(0x02);
static const uint8_t STATE_UUID[16] = CHOTU_UUID(0x03);
static const uint8_t EVENT_UUID[16] = CHOTU_UUID(0x04);
static const uint8_t ACK_UUID[16] = CHOTU_UUID(0x05);
static const uint8_t TIME_UUID[16] = CHOTU_UUID(0x06);

struct __attribute__((packed)) AudioPacket {
  uint16_t seq;
  int16_t samples[FRAME_SAMPLES];
};

static BLEDis deviceInfo;
static BLEBas batteryService;
static BLEService service(SERVICE_UUID);
static BLECharacteristic audioChar(AUDIO_UUID);
static BLECharacteristic stateChar(STATE_UUID);
static BLECharacteristic eventChar(EVENT_UUID);
static BLECharacteristic ackChar(ACK_UUID);
static BLECharacteristic timeChar(TIME_UUID);

static AudioPacket packet;

// Set in the BLE task, read in the main loop.
static volatile uint32_t ackValue, timeValue;
static volatile bool ackPending = false, timePending = false;

static uint32_t readU32(const uint8_t *data) {
  uint32_t value;
  memcpy(&value, data, sizeof(value));
  return value;
}

static void onAck(uint16_t, BLECharacteristic *, uint8_t *data, uint16_t len) {
  if (len != 4) return;
  ackValue = readU32(data);
  ackPending = true;
}

static void onTime(uint16_t, BLECharacteristic *, uint8_t *data, uint16_t len) {
  if (len != 4) return;
  timeValue = readU32(data);
  timePending = true;
}

static void beginNotify(BLECharacteristic &characteristic, uint16_t size) {
  characteristic.setProperties(CHR_PROPS_NOTIFY);
  characteristic.setPermission(BLE_SECURITY, SECMODE_NO_ACCESS);
  characteristic.setMaxLen(size);
  characteristic.begin();
}

static void beginWrite(BLECharacteristic &characteristic, BLECharacteristic::write_cb_t callback) {
  characteristic.setProperties(CHR_PROPS_WRITE);
  characteristic.setPermission(SECMODE_NO_ACCESS, BLE_SECURITY);
  characteristic.setFixedLen(4);
  characteristic.setWriteCallback(callback);
  characteristic.begin();
}

namespace ble {

void begin() {
  Bluefruit.autoConnLed(false);
  Bluefruit.configPrphBandwidth(BANDWIDTH_MAX);
  Bluefruit.begin();
  Bluefruit.setName("Chotu");

  deviceInfo.setManufacturer("Chotu");
  deviceInfo.setModel("Pendant v1");
  deviceInfo.setFirmwareRev(FW_VERSION);
  deviceInfo.begin();
  batteryService.begin();

  service.begin();
  beginNotify(audioChar, sizeof(AudioPacket));

  stateChar.setProperties(CHR_PROPS_READ | CHR_PROPS_NOTIFY);
  stateChar.setPermission(BLE_SECURITY, SECMODE_NO_ACCESS);
  stateChar.setFixedLen(1);
  stateChar.begin();
  stateChar.write8(0);

  beginNotify(eventChar, sizeof(Event));
  beginWrite(ackChar, onAck);
  beginWrite(timeChar, onTime);

  Bluefruit.Advertising.addFlags(BLE_GAP_ADV_FLAGS_LE_ONLY_GENERAL_DISC_MODE);
  Bluefruit.Advertising.addService(service);
  Bluefruit.ScanResponse.addName();
  Bluefruit.Advertising.restartOnDisconnect(true);
  // Units of 0.625 ms: 20 ms for the first 30 s, then about 1 s to save power.
  Bluefruit.Advertising.setInterval(32, 1636);
  Bluefruit.Advertising.setFastTimeout(30);
  Bluefruit.Advertising.start(0);
}

bool connected() {
  return Bluefruit.connected();
}

void setBattery(uint8_t percent) {
  batteryService.write(percent);
  batteryService.notify(percent);
}

void setListening(bool listening) {
  packet.seq = 0;
  stateChar.write8(listening);
  stateChar.notify8(listening);
}

bool audioReady() {
  if (!connected() || !audioChar.notifyEnabled()) return false;
  BLEConnection *conn = Bluefruit.Connection(Bluefruit.connHandle());
  return conn && conn->getMtu() >= sizeof(AudioPacket) + 3;
}

void sendAudio(const int16_t *samples) {
  memcpy(packet.samples, samples, sizeof(packet.samples));
  audioChar.notify(&packet, sizeof(packet));
  packet.seq++;
}

bool eventsReady() {
  return connected() && eventChar.notifyEnabled();
}

bool sendEvent(const Event &event) {
  return eventChar.notify(&event, sizeof(event));
}

bool takeAck(uint32_t &seq) {
  if (!ackPending) return false;
  ackPending = false;
  seq = ackValue;
  return true;
}

bool takeTime(uint32_t &unixTime) {
  if (!timePending) return false;
  timePending = false;
  unixTime = timeValue;
  return true;
}

}  // namespace ble
