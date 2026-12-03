import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/validators.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/form_field.dart';
import 'auth_layout.dart';

/// Create-account screen: the longer form of the two-screen form flow
/// (Sign In -> Create account).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // WEEK 15 - Identifies the Form for validate().
  final _formKey = GlobalKey<FormState>();

  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _studentNumber = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _busy = false; // request in progress
  String? _error; // message shown above the button
  String? _field; // field the server rejected (outlined in red)

  // WEEK 16 - Lifecycle: dispose every controller created above.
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

  /// Validates the form, then creates the account.
  Future<void> _submit() async {
    if (_busy) return;

    // WEEK 15 - Stop here if any validator reports a problem.
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // Grab these before the await: the widget's context must not be used
    // across an async gap.
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);

    // STATE CHANGE: start the spinner, clear old errors.
    setState(() {
      _busy = true;
      _error = null;
      _field = null;
    });
    try {
      // The phone checked the format; the server still checks everything and
      // can reject, for example a student number that is already registered.
      await state.register(
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        studentNumber: _studentNumber.text.trim(),
        password: _password.text,
        confirmPassword: _confirm.text,
      );
      // Success also signs in, which replaces this screen. The snackbar is
      // shown by the messenger captured above, so it survives that change.
      messenger.showSnackBar(
        const SnackBar(content: Text('Welcome to Cliniqo!')),
      );
    } catch (e) {
      if (!mounted) return;
      // STATE CHANGE: stop the spinner and show the server's message.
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
        Form(
          key: _formKey,
          child: Column(
            spacing: 12,
            children: [
              LabeledField(
                label: 'First name',
                controller: _firstName,
                validator: personName('your first name'),
                maxLength: 40,
                invalid: _field == 'firstName',
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.givenName],
              ),
              LabeledField(
                label: 'Last name',
                controller: _lastName,
                validator: personName('your last name'),
                maxLength: 40,
                invalid: _field == 'lastName',
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.familyName],
              ),
              LabeledField(
                label: 'Student number',
                controller: _studentNumber,
                validator: studentNumber,
                hint: '2024-00123',
                maxLength: 20,
                invalid: _field == 'studentNumber',
              ),
              LabeledField(
                label: 'Password (8+ characters, letters and a number)',
                controller: _password,
                validator: newPassword,
                maxLength: 72,
                isPassword: true,
                invalid: _field == 'password',
                autofillHints: const [AutofillHints.newPassword],
              ),
              LabeledField(
                label: 'Confirm password',
                controller: _confirm,
                // Reads the first password box at the moment of checking.
                validator: sameAs(() => _password.text),
                maxLength: 72,
                isPassword: true,
                invalid: _field == 'confirmPassword',
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        if (error != null) ErrorBox(error),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: BusyLabel('Create account', busy: _busy),
        ),
        AuthSwitch(
          question: 'Already registered?',
          action: 'Sign in',
          // WEEK 15 - pop() goes back to Sign In.
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
