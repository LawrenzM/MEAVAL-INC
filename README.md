# PetMate

PetMate is split exactly along the requested deployment design:

```text
Web dashboard (HTML/CSS/JS → Vercel) ─┐
Mobile app (Flutter Android/iOS)       ├── Supabase (auth, database, Edge Functions)
                                       │                ↕
                                       └── Firebase Cloud Messaging → mobile push notifications
ESP32 Arduino device (Bluetooth provisioning + Wi-Fi telemetry) ──→ Supabase Edge Function
```

## Run locally

- Web: run `python app.py`, then open <http://localhost:8000>. You can also deploy the `web/` directory to Vercel. Copy `web/config.example.js` to `web/config.js` and add only your Supabase URL and **anon** key.
- Mobile: `cd mobile && flutter pub get && flutter run`. Configure Firebase with FlutterFire (`flutterfire configure`), which creates the platform Firebase configuration files. The repository intentionally does not contain any project credentials.
- ESP32: open `firmware/petmate_esp32/petmate_esp32.ino` in Arduino IDE, install **ArduinoJson**, select an ESP32 board, then replace the three placeholder constants. The mobile app transmits Wi-Fi credentials through Bluetooth; the feeder publishes water/food readings over Wi-Fi every minute.

## Backend and notifications

1. Create a Supabase project, then run [`supabase/schema.sql`](supabase/schema.sql) in its SQL editor.
2. Create an authenticated user and a `devices` row. Generate a long random `device_key`; put the device UUID/key in the ESP32 sketch.
3. Deploy `supabase/functions/ingest-reading` and set its `SUPABASE_SERVICE_ROLE_KEY` secret in Supabase. Never expose that key to the web app or ESP32.
4. Configure Firebase Cloud Messaging in the Flutter project. Register each signed-in device token in Supabase. A Supabase Database Webhook or an Edge Function can trigger an FCM notification when a reading is low or a feeding is missed.

The public web app uses Supabase's anon key and Row Level Security. The device sends its own private key only to the Edge Function, which verifies it before writing a reading.
