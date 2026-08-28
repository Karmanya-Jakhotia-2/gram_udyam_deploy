# GramUdyam

Flutter rebuild of the GramUdyam rural business advisor mockup, with working
navigation wired across all 15 screens (welcome -> business info -> personal
details -> AI analysis -> feasibility report -> loan scheme decision ->
micro-finance/term-loan -> financial calculation -> EMI plan -> summary plan
-> save & share -> apply support -> success -> my businesses hub).

No network images are used (icon-based illustrations instead).

## Voice + multilingual backend (now wired in)

`lib/services/api_client.dart`, `lib/services/voice_service.dart`,
`lib/providers/locale_provider.dart` and the `/backend` Express server are
now registered in `lib/main.dart` (MultiProvider) and connected on the
welcome screen's mic button + language row. Previously these files existed
in the project but were never plugged into `main.dart`, so the UI ran with
no providers registered — every backend call would have thrown immediately
(no ApiClient in the widget tree), which is why nothing beyond the frontend
appeared to work regardless of whether the backend was live.

### Pointing the app at your live backend

The app defaults to `http://10.0.2.2:4000` (Android emulator -> localhost),
which is **not** your deployed backend. Point it at the real URL at build/run
time:

```
flutter run --dart-define=API_BASE_URL=https://your-live-backend.example.com
```

or for a release build:

```
flutter build apk --dart-define=API_BASE_URL=https://your-live-backend.example.com
```

Also make sure `CORS_ORIGIN` in `backend/.env` includes wherever the app
actually calls from, and that `SARVAM_API_KEY` is set — see
`backend/.env.example`.

## Runn please

```
flutter pub get
flutter gen-l10n   # generates lib/l10n/app_localizations.dart (also runs automatically on `flutter run`/`build`)
flutter run --dart-define=API_BASE_URL=https://your-live-backend.example.com
```

## Backend

```
cd backend
cp .env.example .env   # fill in SARVAM_API_KEY etc.
npm install
npm run dev
```
