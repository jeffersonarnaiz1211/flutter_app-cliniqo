import 'package:flutter/material.dart';

import '../config.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/logo.dart';

/// Shown while reopening a session, or when the server cannot be reached.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 14,
              children: [
                const Logo(),
                if (state.status == SessionStatus.starting)
                  const CircularProgressIndicator(semanticsLabel: 'Loading')
                else ...[
                  ErrorBox(state.startError),
                  const Text('Server: $apiUrl', style: AppText.sub),
                  FilledButton(
                    onPressed: state.start,
                    child: const Text('Try again'),
                  ),
                  TextButton(
                    onPressed: state.logout,
                    child: const Text('Sign out'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
