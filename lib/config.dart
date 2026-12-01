/// Address of the Cliniqo Node.js server (without `/api`).
///
/// Set it when you run or build the app:
///   flutter run --dart-define=API_URL=http://192.168.1.20:3000
///
/// The default, 10.0.2.2, is how the Android emulator reaches your computer.
const String apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:3000',
);
