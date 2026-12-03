# Cliniqo: feature map for Weeks 13-17

Cliniqo lets a student book, move and cancel campus clinic appointments. Each
row says which week's lesson a feature demonstrates and where to find it in the
code. Every file also has `WEEK nn` comments at the exact place a lesson is used.

## Week 13 - Flutter foundations

| Feature to show | Lesson topic | Where |
|---|---|---|
| Figma screens turned into widgets (table below) | Mapping Figma designs to widgets | `lib/screens/` |
| Every screen is a `Scaffold` inside `SafeArea` | Scaffold and screen structure | `booked_screen.dart`, `shell.dart`, `auth_layout.dart` |
| Booking confirmation, Profile, Logo | StatelessWidget and `build()` | `booked_screen.dart`, `profile_screen.dart`, `logo.dart` |
| Appointment cards, panels, headers | Container, Row and Column | `appointment_card.dart`, `common.dart`, `page.dart` |
| App starts in `main()` and runs on the emulator | Toolchain, emulator, starting a project | `lib/main.dart`, `README.md` |

How the Figma screens map to widgets:

| Figma screen | Flutter |
|---|---|
| Login | `LoginScreen` |
| Register | `RegisterScreen` |
| Home | `HomeScreen` |
| Book | `BookScreen` + `DateChips` + `SlotGrid` |
| Confirm | confirm sheet in `widgets/sheets.dart`, then `BookedScreen` |
| Schedule | `ScheduleScreen` + `AppointmentCard` |
| Notifications | `NotificationsScreen` |
| Profile | `ProfileScreen` |

## Week 14 - Static UI

| Feature to show | Lesson topic | Where |
|---|---|---|
| Spacing and sizing between all elements | Row, Column, sizing and spacing | all screens |
| Faint cross icon behind the Home "Need a check-up?" card | Stack and Positioned | `home_screen.dart` |
| Cliniqo logo on Sign In | Asset folder, `Image.asset` | `assets/images/`, `logo.dart`, `pubspec.yaml` |
| Poppins font and one colour palette | Custom fonts and ThemeData | `assets/fonts/`, `theme.dart` |

## Week 15 - Navigation and forms

| Feature to show | Lesson topic | Where |
|---|---|---|
| Route map: `/register`, `/booked` | Designing and registering named routes | `lib/routes.dart`, `main.dart` |
| Sign In -> Create account -> back | `pushNamed`, going back with `pop` | `login_screen.dart`, `register_screen.dart` |
| Confirmation page receives the new appointment | Passing and receiving route arguments | `book_screen.dart`, `booked_screen.dart` |
| Bottom bar with five tabs, Back button returns to Home | Why apps need navigation | `shell.dart` |
| Sign In and Create account forms | Flutter forms | `Form` in both screens, `form_field.dart` |
| "Student numbers look like 2024-00123..." under a field | Validator functions, validation feedback | `core/validators.dart` |
| Two-screen form flow | Two-screen form demo | Sign In -> Create account |

## Week 16 - State and interactivity

| Feature to show | Lesson topic | Where |
|---|---|---|
| Show/hide password, spinner while signing in | StatefulWidget, `setState()` | `form_field.dart`, `login_screen.dart` |
| Controllers created in `initState`/fields, freed in `dispose` | State lifecycle | `login_screen.dart`, `register_screen.dart`, `main.dart` |
| Tap an appointment card to show its reference number | GestureDetector, tap gestures | `appointment_card.dart` |
| Date chips and time slots fade when selected; card grows and arrow turns | Implicit animations | `pickers.dart`, `appointment_card.dart` |
| Book: choose department, date, time, confirm | Interactive screen demo | `book_screen.dart`, `sheets.dart` |
| Reschedule and cancel an appointment | Interactive state updates | `appointment_card.dart`, `sheets.dart` |

## Week 17 - Polish and deployment

| Feature to show | Lesson topic | Where |
|---|---|---|
| One theme controls buttons, fields, bottom bar, snackbars | App-wide ThemeData | `theme.dart` |
| Same colours, text styles, cards and buttons on every screen | Design consistency review | `AppColors`, `AppText`, `common.dart` |
| "No upcoming appointments yet" and similar messages | Handling empty states | `EmptyBox` |
| `const` widgets, one list request at a time, keys on lists | Performance concepts | all screens, `async_body.dart` |
| Layout Inspector | Flutter DevTools, finding layout problems | demo it: open DevTools from Android Studio while the app runs |
| `flutter analyze` and `flutter test` | Testing a release candidate | `test/widget_test.dart` |
| `flutter build apk --release` | Preparing a release build | see below |

## Beyond the lessons (use your own words if you present these)

- **Talking to a server:** `async`/`await`, JSON, `lib/core/`.
- **Shared state with `ChangeNotifier`:** `lib/state/app_state.dart`. The lessons
  teach `setState()`; this goes one step further so the tabs, the Alerts badge
  and the signed-in student are shared across screens.
- **Staying signed in:** secure storage on the phone.
- **Error handling:** offline, timeout, expired session, server errors, retry
  button (`api_client.dart`, `async_body.dart`, `ErrorBox`).

## Suggested order for the video

1. Run the app, show the logo and Sign In (Weeks 13-14).
2. Submit an empty form and a bad password to show validation (Week 15).
3. Create account, then go back (Week 15).
4. Sign in, show Home and the Stack banner (Weeks 14, 16).
5. Book an appointment and show the confirmation page (Weeks 15, 16).
6. Schedule: tap a card, reschedule, cancel (Week 16).
7. Alerts and Profile: Larger text, Log out (Weeks 16-17).
8. Turn the server off and show the error and Try again (Week 17).
9. Open DevTools, show the code, then the release build (Week 17).

## Release candidate checklist (Week 17)

```
flutter analyze
flutter test
flutter build apk --release --dart-define=API_URL=https://your-server
```

The APK is at `build/app/outputs/flutter-apk/app-release.apk`.
