import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/validators.dart';
import '../routes.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/form_field.dart';
import 'auth_layout.dart';

/// Sign In screen.
///
/// WEEK 15 (Forms) + WEEK 16 (StatefulWidget): the screen keeps changing
/// while the student types and while the request is running, so it needs a
/// State object.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // WEEK 15 - The key identifies the Form so we can call validate() on it.
  final _formKey = GlobalKey<FormState>();

  // Controllers read what is typed. They must be disposed (below).
  final _login = TextEditingController();
  final _password = TextEditingController();

  // State that changes what the screen shows:
  bool _busy = false; // true while waiting for the server (shows a spinner)
  String? _error; // message from the server or the network, if any
  String? _field; // which field the server rejected, to outline it in red

  // WEEK 16 - Lifecycle: free the controllers when the screen goes away.
  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Checks the form, then signs in through the shared state.
  Future<void> _submit() async {
    // Ignore a second tap while the first request is still running.
    if (_busy) return;

    // WEEK 15 - Run every validator. If any fails, Flutter shows the message
    // under that field and we stop without calling the server.
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // STATE CHANGE: show the spinner and clear old errors.
    setState(() {
      _busy = true;
      _error = null;
      _field = null;
    });
    try {
      // On success AppState switches to the signed-in screens, so this screen
      // is replaced and nothing more needs to happen here.
      await AppScope.read(context).login(_login.text.trim(), _password.text);
    } catch (e) {
      // The student may have left the screen while waiting.
      if (!mounted) return;
      // STATE CHANGE: stop the spinner and show what went wrong.
      setState(() {
        _busy = false;
        _error = errorMessage(e);
        _field = e is ApiException ? e.field : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return AuthLayout(
      title: 'Sign In',
      children: [
        // WEEK 15 - Form groups the fields so they are validated together.
        Form(
          key: _formKey,
          child: Column(
            spacing: 12,
            children: [
              LabeledField(
                label: 'Student number',
                controller: _login,
                validator: notEmpty('your student number'),
                hint: '2024-00123',
                maxLength: 40,
                invalid: _field == 'login',
                autofillHints: const [AutofillHints.username],
              ),
              LabeledField(
                label: 'Password',
                controller: _password,
                validator: notEmpty('your password'),
                maxLength: 100,
                isPassword: true,
                invalid: _field == 'password',
                autofillHints: const [AutofillHints.password],
                // "Done" on the keyboard submits, like pressing the button.
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        // Only exists while there is an error to show.
        if (error != null) ErrorBox(error),
        FilledButton(
          // A null onPressed disables the button while busy.
          onPressed: _busy ? null : _submit,
          child: BusyLabel('Sign In', busy: _busy),
        ),
        AuthSwitch(
          question: 'New here?',
          action: 'Create an account',
          // WEEK 15 - Go to another screen by its route name. The Back button
          // (or pop) returns here.
          onPressed: _busy
              ? null
              : () => Navigator.of(context).pushNamed(Routes.register),
        ),
      ],
    );
  }
}
