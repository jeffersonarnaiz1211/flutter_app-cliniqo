import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';

// Question and answer pairs for the Support section. A list of records keeps
// the text in one place and lets the screen build the tiles in a loop.
const List<(String, String)> _faq = [
  (
    'How early can I cancel?',
    'Up to 24 hours before your appointment. If you book inside the last 24 '
        'hours, you can still cancel for 2 hours after booking. After that, '
        'please contact the clinic.',
  ),
  (
    'How many appointments can I have?',
    'You can hold up to 3 upcoming appointments at a time.',
  ),
  (
    'How far ahead can I book?',
    "Up to 30 days ahead, during the provider's working hours.",
  ),
  (
    'I forgot my password.',
    'Please visit the clinic with your school ID so staff can reset it for you.',
  ),
];

/// The Profile tab: account details, preferences, FAQ and log out.
/// Stateless (Week 13) because everything it shows comes from AppState.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.me;
    // One outline shared by the switch row and the FAQ tiles, for consistency.
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: AppColors.line, width: 1.5),
    );
    return TabPage(
      title: 'Profile',
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user?.name ?? '', style: AppText.h3),
              Text('Student number ${user?.login ?? ''}', style: AppText.sub),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const Text('Preferences', style: AppText.h2),
        const SizedBox(height: 8),
        Material(
          color: Colors.white,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          // Accessibility preference. It is saved on the phone and applied to the
          // whole app in main.dart.
          child: SwitchListTile(
            title: const Text('Larger text'),
            value: state.largeText,
            // STATE CHANGE: store the choice; every screen rebuilds with bigger text.
            onChanged: state.setLargeText,
          ),
        ),
        const SizedBox(height: 16),
        const Text('Support', style: AppText.h2),
        const SizedBox(height: 8),
        // WEEK 13/14 - One expandable tile per question, built in a loop.
        for (final (question, answer) in _faq)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ExpansionTile(
              shape: shape,
              collapsedShape: shape,
              title: Text(
                question,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink,
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(answer, style: AppText.sub)],
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton(
          style: dangerButtonStyle,
          // Signs out; AppState then switches the app back to Sign In.
          onPressed: state.logout,
          child: const Text('Log out'),
        ),
      ],
    );
  }
}
