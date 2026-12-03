# Cliniqo student app (Flutter)

The Flutter version of the student web app in `mobile/`. It uses the same
Node.js server and database. Staff, providers and admins keep using the website
at `/admin`.

## Setup

You need Flutter 3.38 or newer (`flutter --version`) and Node.js.

Put this `flutter_app` folder in the root of the `cliniqo` repo.

**1. Start the server** (terminal 1, in the repo root):

```
npm install
npm start
```

**2. Prepare the app** (terminal 2, once only):

```
cd flutter_app
flutter create --platforms=android,ios --org com.cliniqo --project-name cliniqo .
flutter pub get
dart run tool/configure_android.dart
```

`flutter create` adds the `android/` and `ios/` folders and keeps the files that
are already here.

**3. Run it**

| Where | Command |
|---|---|
| Android emulator | `flutter run` |
| Real phone, same Wi-Fi as your computer | `flutter run --dart-define=API_URL=http://YOUR-PC-IP:3000` |
| Deployed server | `flutter run --dart-define=API_URL=https://your-app.onrender.com` |
| iOS simulator (macOS only) | `flutter run --dart-define=API_URL=http://localhost:3000` |

Find your PC's IP with `ipconfig` (Windows) or `ifconfig` (macOS/Linux). If a
phone cannot connect on Windows, allow Node.js through the firewall.

Demo student: `2024-00123` / `Student@1` (dummy data from the server's seed).

## Test and build

```
flutter test
flutter build apk --release --dart-define=API_URL=https://your-app.onrender.com
```

`API_URL` is fixed at build time. Use HTTPS for anything beyond local testing:
over plain HTTP, passwords travel unencrypted. The generated Android project
signs release builds with the debug key, which is fine for a class demo but not
for publishing to a store.

## Course mapping

`FEATURE_MAP.md` lists every feature with the week it comes from. The code has
`WEEK nn` comments where each lesson is used.

## Where things are

| Web app | Flutter |
|---|---|
| `mobile/js/app.js` (API calls) | `lib/core/` |
| `mobile/js/app.js` (shared state) | `lib/state/app_state.dart` |
| `mobile/js/app.js` (views) | `lib/screens/` |
| Cards, sheets, date and time pickers | `lib/widgets/` |
| Route names | `lib/routes.dart` |
| Form validators | `lib/core/validators.dart` |
| `mobile/css/app.css` | `lib/theme.dart` |

## Differences from the web app

- Sign-in is stored in the phone's encrypted storage and sent to the server as
  the same cookie the browser used, so the server is unchanged. It still expires
  when the server says so.
- If the server cannot be reached at start-up, you stay signed in and get a
  **Try again** button.
- Pull down on a tab to refresh (not on Profile).
- The cancel reason is limited to 120 characters, matching the server. The web
  form accepts 200, which the server rejects.

## Note on Flutter 3.47 and later

`flutter analyze` may show an info message saying that
`package:flutter/material.dart` is deprecated in favour of `material_ui`. The
app still uses the built-in import so that it also works on older versions.

Fonts: Poppins, under the SIL Open Font License (`assets/fonts/OFL.txt`).
