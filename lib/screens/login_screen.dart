import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/form_field.dart';
import 'auth_layout.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _field;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final login = _login.text.trim();
    final password = _password.text;
    if (login.isEmpty || password.isEmpty) {
      setState(() {
        _error = 'Enter your student number and password.';
        _field = login.isEmpty ? 'login' : 'password';
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _field = null;
    });
    try {
      await AppScope.read(context).login(login, password);
    } catch (e) {
      if (!mounted) return;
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
        LabeledField(
          label: 'Student number',
          controller: _login,
          hint: '2024-00123',
          maxLength: 40,
          invalid: _field == 'login',
          autofillHints: const [AutofillHints.username],
        ),
        LabeledField(
          label: 'Password',
          controller: _password,
          maxLength: 100,
          isPassword: true,
          invalid: _field == 'password',
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        if (error != null) ErrorBox(error),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: BusyLabel('Sign In', busy: _busy),
        ),
        AuthSwitch(
          question: 'New here?',
          action: 'Create an account',
          onPressed: _busy
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RegisterScreen(),
                  ),
                ),
        ),
      ],
    );
  }
}
