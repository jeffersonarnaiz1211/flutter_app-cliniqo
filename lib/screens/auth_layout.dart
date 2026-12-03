import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/logo.dart';

/// Centred layout shared by Sign In and Create account.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              // Keeps the form a readable width on tablets.
              constraints: const BoxConstraints(maxWidth: 440),
              // Lets the phone's password manager fill in the fields.
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    const Logo(),
                    const SizedBox(height: 14),
                    Text(title, textAlign: TextAlign.center, style: AppText.h1),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "New here? Create an account" style line.
class AuthSwitch extends StatelessWidget {
  const AuthSwitch({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
  });

  final String question;
  final String action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: AppText.sub),
        TextButton(onPressed: onPressed, child: Text(action)),
      ],
    );
  }
}
