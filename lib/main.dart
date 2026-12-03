import 'package:flutter/material.dart';

import 'config.dart';
import 'core/api_client.dart';
import 'core/cliniqo_api.dart';
import 'core/secure_store.dart';
import 'routes.dart';
import 'screens/login_screen.dart';
import 'screens/shell.dart';
import 'screens/start_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

// WEEK 13 - Flutter foundations: main() is where every Flutter app starts.
void main() {
  // Needed before using plugins (secure storage) ahead of runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Build the layers from the bottom up: storage -> HTTP client -> API ->
  // shared state. Each layer only knows about the one below it, which keeps
  // the screens free of networking code.
  final client = ApiClient(baseUrl: apiUrl, store: const SecureStore());
  // ..start() runs right away: it reopens a saved session while the first
  // frame is already showing the loading screen.
  final state = AppState(CliniqoApi(client))..start();

  runApp(CliniqoApp(state: state));
}

/// The root widget. It is stateful (Week 16) because it listens to the app
/// state in order to close open screens when the student signs in or out.
class CliniqoApp extends StatefulWidget {
  const CliniqoApp({super.key, required this.state});

  final AppState state;

  @override
  State<CliniqoApp> createState() => _CliniqoAppState();
}

class _CliniqoAppState extends State<CliniqoApp> {
  // A key lets us control the Navigator from outside the widget tree.
  final _navigator = GlobalKey<NavigatorState>();

  // The last session status we saw, to tell real changes from other updates.
  late SessionStatus _status;

  // WEEK 16 - State lifecycle: initState runs once when the widget is created.
  @override
  void initState() {
    super.initState();
    _status = widget.state.status;
    // Listen for changes. Must be paired with removeListener in dispose.
    widget.state.addListener(_onStateChanged);
  }

  // WEEK 16 - State lifecycle: dispose runs once when the widget is removed.
  // Releasing the listener here prevents memory leaks.
  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    super.dispose();
  }

  /// Signing in or out closes any open sheet or pushed screen.
  /// Why: without this, a session that expires while the student is on the
  /// confirmation page would leave a signed-out student on a signed-in screen.
  void _onStateChanged() {
    // Ignore updates that are not a sign-in or sign-out (badge count, tab...).
    if (widget.state.status == _status) return;
    _status = widget.state.status;
    _navigator.currentState?.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    // AppScope makes the shared state reachable from every screen below it.
    return AppScope(
      state: widget.state,
      child: MaterialApp(
        title: 'Cliniqo',
        debugShowCheckedModeBanner: false,
        // WEEK 14 / 17 - One ThemeData for the whole app (see theme.dart), so
        // colours, fonts and buttons stay consistent on every screen.
        theme: buildTheme(),
        navigatorKey: _navigator,
        // WEEK 15 - Named routes (see routes.dart).
        routes: appRoutes,
        builder: (context, child) {
          // Accessibility: "Larger text" adds 20% on top of the phone's own
          // text size instead of replacing it, so system settings still apply.
          final media = MediaQuery.of(context);
          final large = AppScope.of(context).largeText;
          final systemScale = media.textScaler.scale(15) / 15;
          return MediaQuery(
            data: large
                ? media.copyWith(
                    textScaler: TextScaler.linear(systemScale * 1.2),
                  )
                : media,
            child: child!,
          );
        },
        home: const _Root(),
      ),
    );
  }
}

/// Chooses the first screen from the session status.
/// Why a switch instead of navigating: the screen follows the state, so there
/// is no way to end up on the wrong screen after a sign-out.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    return switch (AppScope.of(context).status) {
      SessionStatus.starting ||
      SessionStatus.unreachable => const StartScreen(),
      SessionStatus.signedOut => const LoginScreen(),
      SessionStatus.signedIn => const Shell(),
    };
  }
}
