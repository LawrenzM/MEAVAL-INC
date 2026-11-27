// PetMate ESP32 firmware: BLE provisioning + Wi-Fi telemetry.
// Libraries: ESP32 Arduino core, ArduinoJson (install through Arduino Library Manager).
#include <WiFi.h>
#include <HTTPClient.h>
#include <Preferences.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <ArduinoJson.h>

const char* DEVICE_ID = "REPLACE_WITH_SUPABASE_DEVICE_UUID";
const char* DEVICE_KEY = "REPLACE_WITH_PRIVATE_DEVICE_KEY";
const char* INGEST_URL = "https://YOUR_PROJECT.supabase.co/functions/v1/ingest-reading";
const char* SERVICE_UUID = "6e400001-b5a3-f393-e0a9-e50e24dcca9e";
const char* WIFI_CHARACTERISTIC_UUID = "6e400002-b5a3-f393-e0a9-e50e24dcca9e";
const int WATER_SENSOR_PIN = 34;
const int FOOD_SENSOR_PIN = 35;

Preferences preferences;
BLECharacteristic* wifiCharacteristic;
unsigned long lastUpload = 0;

class WifiProvisionCallbacks : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* characteristic) override {
    StaticJsonDocument<256> config;
    if (deserializeJson(config, characteristic->getValue()) != DeserializationError::Ok) return;
    const char* ssid = config["ssid"];
    const char* password = config["password"];
    if (!ssid || !password) return;
    preferences.putString("ssid", ssid);
    preferences.putString("password", password);
    characteristic->setValue("saved");
    delay(400);
    ESP.restart();
  }
};

void startBluetooth() {
  BLEDevice::init((String("PetMate-") + String((uint32_t)ESP.getEfuseMac(), HEX)).c_str());
  BLEServer* server = BLEDevice::createServer();
  BLEService* service = server->createService(SERVICE_UUID);
  wifiCharacteristic = service->createCharacteristic(WIFI_CHARACTERISTIC_UUID, BLECharacteristic::PROPERTY_WRITE | BLECharacteristic::PROPERTY_READ);
  wifiCharacteristic->setCallbacks(new WifiProvisionCallbacks());
  wifiCharacteristic->setValue("Send Wi-Fi JSON");
  service->start();
  BLEAdvertising* advertising = BLEDevice::getAdvertising();
  advertising->addServiceUUID(SERVICE_UUID);
  advertising->start();
}

bool connectWifi() {
  String ssid = preferences.getString("ssid", "");
  String password = preferences.getString("password", "");
  if (ssid.isEmpty()) return false;
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid.c_str(), password.c_str());
  for (int attempt = 0; attempt < 20 && WiFi.status() != WL_CONNECTED; attempt++) delay(500);
  return WiFi.status() == WL_CONNECTED;
}

void publishReading() {
  if (WiFi.status() != WL_CONNECTED) return;
  StaticJsonDocument<256> body;
  body["device_id"] = DEVICE_ID;
  body["water_level"] = map(analogRead(WATER_SENSOR_PIN), 0, 4095, 0, 100);
  body["food_level"] = map(analogRead(FOOD_SENSOR_PIN), 0, 4095, 0, 100);
  String json; serializeJson(body, json);
  HTTPClient http;
  http.begin(INGEST_URL);
  http.addHeader("Content-Type", "application/json");
  http.addHeader("x-device-key", DEVICE_KEY);
  http.POST(json);
  http.end();
}

void setup() {
  Serial.begin(115200);
  pinMode(WATER_SENSOR_PIN, INPUT); pinMode(FOOD_SENSOR_PIN, INPUT);
  preferences.begin("petmate", false);
  startBluetooth(); // remains available for re-provisioning and local app control
  connectWifi();
}

void loop() {
  if (WiFi.status() != WL_CONNECTED) connectWifi();
  if (millis() - lastUpload > 60000) { publishReading(); lastUpload = millis(); }
  delay(100);
}
