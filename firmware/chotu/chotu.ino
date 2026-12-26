// Chotu pendant firmware v0.1 for Seeed XIAO nRF52840.
// Core: "Seeed nRF52 Boards" (Seeeduino:nrf52), not the mbed one.

#include <bluefruit.h>

const char FW_VERSION[] = "0.1.0";

// Switch between D1 and GND. Closed = listening.
const int SWITCH_PIN = D1;

// Audio: 16 bit little endian mono at 8 kHz, 10 ms per packet.
const int SAMPLE_RATE = 8000;
const int FRAME_SAMPLES = 80;
const uint32_t FRAME_US = 10000;

struct __attribute__((packed)) AudioPacket {
  uint16_t seq;
  int16_t samples[FRAME_SAMPLES];
};

// C407xxxx-5E0A-4B1D-9C3E-2F6A7B8C9D00, least significant byte first.
// 0001 service, 0002 audio, 0003 active state
const uint8_t SERVICE_UUID[16] = {0x00, 0x9D, 0x8C, 0x7B, 0x6A, 0x2F, 0x3E, 0x9C,
                                  0x1D, 0x4B, 0x0A, 0x5E, 0x01, 0x00, 0x07, 0xC4};
const uint8_t AUDIO_UUID[16] = {0x00, 0x9D, 0x8C, 0x7B, 0x6A, 0x2F, 0x3E, 0x9C,
                                0x1D, 0x4B, 0x0A, 0x5E, 0x02, 0x00, 0x07, 0xC4};
const uint8_t STATE_UUID[16] = {0x00, 0x9D, 0x8C, 0x7B, 0x6A, 0x2F, 0x3E, 0x9C,
                                0x1D, 0x4B, 0x0A, 0x5E, 0x03, 0x00, 0x07, 0xC4};

BLEDis deviceInfo;
BLEBas battery;
BLEService chotuService(SERVICE_UUID);
BLECharacteristic audioChar(AUDIO_UUID);
BLECharacteristic stateChar(STATE_UUID);

AudioPacket packet;
bool active = false;
bool lastReading = false;
uint32_t lastChangeMs = 0;
uint32_t lastFrameUs = 0;

// STUB: sends a 200 Hz square wave so the BLE link can be tested.
// Replace with real mic samples once the mic is wired.
void readMic(int16_t *out, int count) {
  static int phase = 0;
  const int period = SAMPLE_RATE / 200;
  for (int i = 0; i < count; i++) {
    out[i] = phase < period / 2 ? 2000 : -2000;
    phase = (phase + 1) % period;
  }
}

// STUB: fixed value, the battery is not measured yet.
uint8_t readBatteryPercent() {
  return 100;
}

// The onboard LED is active low.
void setLed(bool red, bool green, bool blue) {
  digitalWrite(LED_RED, red ? LOW : HIGH);
  digitalWrite(LED_GREEN, green ? LOW : HIGH);
  digitalWrite(LED_BLUE, blue ? LOW : HIGH);
}

// Red: listening. Green: connected. Blue blink: waiting for the phone.
void updateLed() {
  if (active) {
    setLed(true, false, false);
  } else if (Bluefruit.connected()) {
    setLed(false, true, false);
  } else {
    setLed(false, false, millis() % 1000 < 100);
  }
}

void updateSwitch() {
  bool reading = digitalRead(SWITCH_PIN) == LOW;
  if (reading != lastReading) {
    lastReading = reading;
    lastChangeMs = millis();
  }
  if (reading != active && millis() - lastChangeMs > 30) {
    active = reading;
    packet.seq = 0;
    stateChar.write8(active);
    stateChar.notify8(active);
    Serial.println(active ? "active" : "idle");
  }
}

void streamAudio() {
  if (!active || !Bluefruit.connected() || !audioChar.notifyEnabled()) return;
  if (micros() - lastFrameUs < FRAME_US) return;
  lastFrameUs = micros();

  // A packet must fit in one notification (3 bytes are ATT header).
  BLEConnection *conn = Bluefruit.Connection(Bluefruit.connHandle());
  if (!conn || conn->getMtu() < sizeof(packet) + 3) return;

  readMic(packet.samples, FRAME_SAMPLES);
  audioChar.notify(&packet, sizeof(packet));
  packet.seq++;
}

void setup() {
  Serial.begin(115200);
  pinMode(SWITCH_PIN, INPUT_PULLUP);
  pinMode(LED_RED, OUTPUT);
  pinMode(LED_GREEN, OUTPUT);
  pinMode(LED_BLUE, OUTPUT);
  setLed(false, false, false);

  Bluefruit.autoConnLed(false);
  Bluefruit.configPrphBandwidth(BANDWIDTH_MAX);
  Bluefruit.begin();
  Bluefruit.setName("Chotu");

  deviceInfo.setManufacturer("Chotu");
  deviceInfo.setModel("Pendant v1");
  deviceInfo.setFirmwareRev(FW_VERSION);
  deviceInfo.begin();

  battery.begin();
  battery.write(readBatteryPercent());

  chotuService.begin();

  audioChar.setProperties(CHR_PROPS_NOTIFY);
  audioChar.setPermission(SECMODE_OPEN, SECMODE_NO_ACCESS);
  audioChar.setMaxLen(sizeof(AudioPacket));
  audioChar.begin();

  stateChar.setProperties(CHR_PROPS_READ | CHR_PROPS_NOTIFY);
  stateChar.setPermission(SECMODE_OPEN, SECMODE_NO_ACCESS);
  stateChar.setFixedLen(1);
  stateChar.begin();
  stateChar.write8(0);

  Bluefruit.Advertising.addFlags(BLE_GAP_ADV_FLAGS_LE_ONLY_GENERAL_DISC_MODE);
  Bluefruit.Advertising.addService(chotuService);
  Bluefruit.ScanResponse.addName();
  Bluefruit.Advertising.restartOnDisconnect(true);
  Bluefruit.Advertising.start(0);
}

void loop() {
  updateSwitch();
  updateLed();
  streamAudio();
  delay(1);
}
