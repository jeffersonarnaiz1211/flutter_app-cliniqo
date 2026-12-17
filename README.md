# Cliniqo student app (Flutter)

Cliniqo lets a student book, reschedule and cancel campus clinic appointments
from their phone. This is the Flutter version of the student web app in
`mobile/`. It uses the same Node.js server and database as the website.
Staff, providers and admins keep using the website at `/admin`.

**Live server:** https://cliniqo-b1ov.onrender.com

> The server runs on Render's free tier, so it goes to sleep when idle. The
> first request after a while can take up to about a minute. The app waits up
> to 70 seconds before showing a timeout message.

## Features

- Sign in and create a student account, with instant form validation that
  matches the server's rules
- Stay signed in: the session is kept in the phone's encrypted storage
- Home: greeting, shortcut to booking, and your next appointment
- Book: choose a department, a date and a time, then confirm
- Schedule: Upcoming and Past appointments, tap a card to see its reference
  number, reschedule or cancel
- Alerts: booking confirmations and reminders, filter by All, Reminders or
  Bookings, Mark all read, unread badge on the bottom bar
- Profile: account details, **Larger text** setting (saved on the phone), FAQ
  and Log out
- Pull down to refresh on Home, Book, Schedule and Alerts
- Friendly errors for offline, timeout, expired session and server problems,
  with a **Try again** button at start-up

### Booking rules (enforced by the server)

| Rule | Value |
|---|---|
| Upcoming appointments you can hold | 3 |
| How far ahead you can book | 30 days |
| Cancel or reschedule | Up to 24 hours before the visit |
| New booking made inside the 24 hours | Can be cancelled for 2 hours after booking (no reschedule) |
| Cancel reason | Optional, up to 120 characters |

The app only displays these rules. The server calculates them, so the app and
the website always agree.

## Requirements

- Flutter 3.38 or newer (`flutter --version`), Dart SDK 3.10 or newer
- Android Studio (Android emulator) and/or Xcode (iOS simulator, macOS only)
- Node.js 18 or newer, only if you want to run the server locally

## Setup

Put this `flutter_app` folder in the root of the `cliniqo` repo.

### 1. Choose a server

**Option A: use the deployed server (easiest).** No local server needed. Pass
the Render URL when you run the app (see step 3).

**Option B: run the server locally.** In the repo root:

```
npm install
npm start
```

The server listens on port 3000.

### 2. Prepare the app (once only)

```
cd flutter_app
flutter create --platforms=android,ios --org com.cliniqo --project-name cliniqo .
flutter pub get
dart run tool/configure_android.dart
```

`flutter create` adds the `android/` and `ios/` folders and keeps the files
that are already here. `configure_android.dart` then adds the internet
permission (needed in release builds), sets the app name to Cliniqo, turns off
cloud backup of the saved sign-in, and installs the Cliniqo launcher icon. It is
safe to run more than once.

### 3. Run it

| Where | Command |
|---|---|
| Deployed server (Render) | `flutter run --dart-define=API_URL=https://cliniqo-b1ov.onrender.com` |
| Android emulator + local server | `flutter run` |
| Real phone + local server, same Wi-Fi | `flutter run --dart-define=API_URL=http://YOUR-PC-IP:3000` |
| iOS simulator + local server (macOS only) | `flutter run --dart-define=API_URL=http://localhost:3000` |

`API_URL` is the server address without `/api`. If you do not pass it, the app
uses `http://10.0.2.2:3000`, which is how the Android emulator reaches your
computer.

Find your PC's IP with `ipconfig` (Windows) or `ifconfig` (macOS/Linux). If a
phone cannot connect on Windows, allow Node.js through the firewall.

Demo student: `2024-00123` / `Student@1` (dummy data from the server's seed).
Staff accounts cannot sign in to the app. Use the website at `/admin` instead.

## Test and build

```
flutter analyze
flutter test
flutter build apk --release --dart-define=API_URL=https://cliniqo-b1ov.onrender.com
```

The APK is at `build/app/outputs/flutter-apk/app-release.apk`.

`API_URL` is fixed at build time, so build a separate APK for each server.
Always use HTTPS beyond local testing: over plain HTTP, passwords travel
unencrypted. The generated Android project signs release builds with the debug
key, which is fine for a class demo but not for publishing to a store.

The tests in `test/widget_test.dart` cover date and time formatting, adding
days across months and years, reading an appointment from the server response,
the 24-hour cutoff and grace period, and the form validators.

## Deployment (Render)

The server (Express API, admin site and student web app) is deployed on Render
from the repo-root `dockerfile`:

- Image: `node:22-alpine`, runs as the unprivileged `node` user
- Command: `node server/index.js`
- Copies only `server/`, `mobile/` and `admin/`
- Production mode (`NODE_ENV=production`) requires `JWT_SECRET` and
  `DATABASE_URL` to be set as environment variables on Render
- The production database is Supabase (`DATABASE_URL`). The local PGlite
  database is a dev dependency and is not installed in the image
- Render sets `PORT` itself (default 3000)

Live at https://cliniqo-b1ov.onrender.com

## Project structure

```
lib/
  main.dart            App start, theme, Larger text, first-screen switch
  config.dart          API_URL (set with --dart-define)
  routes.dart          Named routes: /register, /booked
  theme.dart           Colours, text styles and the app-wide ThemeData
  core/                API client, endpoints, models, validators, formats,
                       secure storage
  state/app_state.dart Shared state (ChangeNotifier + AppScope)
  screens/             Login, Register, Home, Book, Schedule,
                       Notifications, Profile, Booked, Shell (bottom bar)
  widgets/             Appointment card, pickers, sheets, form field, logo,
                       common widgets, async loading body
tool/configure_android.dart   One-time Android setup
test/widget_test.dart         Unit tests
assets/                       Logo, Poppins font, launcher icons
```

### Where things are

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

- Sign-in is stored in the phone's encrypted storage (Android Keystore / iOS
  Keychain) and sent to the server as the same cookie the browser used, so the
  server is unchanged. It still expires when the server says so.
- If the server cannot be reached at start-up, you stay signed in and get a
  **Try again** button, or you can sign out.
- Pull down on a tab to refresh (not on Profile).
- The cancel reason is limited to 120 characters, matching the server. The web
  form accepts 200, which the server rejects.
- **Larger text** adds 20% on top of the phone's own text size setting.

## Course mapping

`FEATURE_MAP.md` lists every feature with the week (13 to 17) it comes from.
The code has `WEEK nn` comments where each lesson is used.

## Note on Flutter 3.47 and later

`flutter analyze` may show an info message saying that
`package:flutter/material.dart` is deprecated in favour of `material_ui`. The
app still uses the built-in import so that it also works on older versions.

## Credits

Fonts: Poppins, under the SIL Open Font License (`assets/fonts/OFL.txt`).
