import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/form_field.dart';
import 'auth_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _studentNumber = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _field;

  @override
  void dispose() {
    for (final c in [
      _firstName,
      _lastName,
      _studentNumber,
      _password,
      _confirm,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _field = null;
    });
    try {
      // The server checks every field and says which one is wrong.
      await state.register(
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        studentNumber: _studentNumber.text.trim(),
        password: _password.text,
        confirmPassword: _confirm.text,
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('Welcome to Cliniqo!')),
      );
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
      title: 'Create account',
      children: [
        LabeledField(
          label: 'First name',
          controller: _firstName,
          maxLength: 40,
          invalid: _field == 'firstName',
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.givenName],
        ),
        LabeledField(
          label: 'Last name',
          controller: _lastName,
          maxLength: 40,
          invalid: _field == 'lastName',
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.familyName],
        ),
        LabeledField(
          label: 'Student number',
          controller: _studentNumber,
          hint: '2024-00123',
          maxLength: 20,
          invalid: _field == 'studentNumber',
        ),
        LabeledField(
          label: 'Password (8+ characters, letters and a number)',
          controller: _password,
          maxLength: 72,
          isPassword: true,
          invalid: _field == 'password',
          autofillHints: const [AutofillHints.newPassword],
        ),
        LabeledField(
          label: 'Confirm password',
          controller: _confirm,
          maxLength: 72,
          isPassword: true,
          invalid: _field == 'confirmPassword',
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        if (error != null) ErrorBox(error),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: BusyLabel('Create account', busy: _busy),
        ),
        AuthSwitch(
          question: 'Already registered?',
          action: 'Sign in',
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
