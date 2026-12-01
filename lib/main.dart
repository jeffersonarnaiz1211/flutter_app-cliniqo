import 'package:flutter/material.dart';

import 'config.dart';
import 'core/api_client.dart';
import 'core/cliniqo_api.dart';
import 'core/secure_store.dart';
import 'screens/login_screen.dart';
import 'screens/shell.dart';
import 'screens/start_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final client = ApiClient(baseUrl: apiUrl, store: const SecureStore());
  final state = AppState(CliniqoApi(client))..start();
  runApp(CliniqoApp(state: state));
}

class CliniqoApp extends StatefulWidget {
  const CliniqoApp({super.key, required this.state});

  final AppState state;

  @override
  State<CliniqoApp> createState() => _CliniqoAppState();
}

class _CliniqoAppState extends State<CliniqoApp> {
  final _navigator = GlobalKey<NavigatorState>();
  late SessionStatus _status;

  @override
  void initState() {
    super.initState();
    _status = widget.state.status;
    widget.state.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    super.dispose();
  }

  /// Signing in or out closes any open sheet or pushed screen.
  void _onStateChanged() {
    if (widget.state.status == _status) return;
    _status = widget.state.status;
    _navigator.currentState?.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: MaterialApp(
        title: 'Cliniqo',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        navigatorKey: _navigator,
        builder: (context, child) {
          // "Larger text" adds 20% on top of the phone's own text size.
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
