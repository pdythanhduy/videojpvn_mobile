# JP–VI–EN Learning App (Flutter)

This is a minimal, runnable scaffold for a JP–VI–EN language learning app with:
- Learn page showing bilingual subtitles
- Azure TTS and Translate service stubs (via backend proxy)
- Bottom tabs: Learn, Flashcards, Listening, Settings
- Sample conversation JSON wired in

## Prerequisites
- Flutter SDK (already in repo under `flutter/`)
- Android Studio with Android SDK
- Node.js 18+

## Run (Android)
1. Start Android emulator or connect a device.
2. Install dependencies:
```bash
cd ../videojpvn_mobile
..\flutter\bin\flutter.bat pub get
```
3. Run the app:
```bash
..\flutter\bin\flutter.bat run -d emulator-5554
```

If you see the Learn page listing Japanese + Vietnamese lines, you are set.

## Configure Services
Azure and Google keys should NOT be shipped in the app. Use the provided Node.js proxy.

### Backend stub
Location: `videoJPVN/backend/server_stub`

1. Install deps and run:
```bash
cd ../../videoJPVN/backend/server_stub
npm install
set AZURE_TTS_KEY=YOUR_AZURE_KEY
set AZURE_TTS_REGION=japaneast
npm run dev
```
Health check: `http://localhost:3001/health`

2. Endpoints
- `POST /translate` -> body: `{ text, source, target }` returns `{ translated }` (echo in stub)
- `POST /tts` -> body: `{ text, voiceName }` returns `audio/mpeg`

### Flutter usage
- `lib/services/azure_tts_service.dart`: shows how to call Azure TTS directly (for reference). Prefer hitting your backend `/tts` to avoid exposing keys.
- `lib/services/translate_service.dart`: posts to `/translate` on your backend.

## Structure
- `lib/models/subtitle.dart`: Conversation, SubtitleLine, TimedToken
- `lib/models/flashcard.dart`: Flashcard model (SQLite-ready)
- `lib/main.dart`: bottom tabs and Learn page loading `assets/data/sample_conversation.json`
- `assets/data/sample_conversation.json`: sample conversation with token timings

## Next steps
- Karaoke highlighting with `audioplayers`: sync tokens by audio time
- Flashcards with `sqflite` local DB
- Instant dictionary popup + TTS play
- Monetization stubs: `google_mobile_ads`, `in_app_purchase`

## Notes
- Colors: blue + white; Material 3 enabled
- Comments in services indicate where to connect Azure/Google APIs
