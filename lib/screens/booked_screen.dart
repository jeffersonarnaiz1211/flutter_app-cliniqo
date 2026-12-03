import 'package:flutter/material.dart';

import '../core/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/appointment_card.dart';

/// Confirmation shown after a successful booking.
///
/// WEEK 15 - Route arguments: this screen is opened with
/// `Navigator.pushNamed(context, Routes.booked, arguments: appointment)` and
/// reads the appointment back in build(). It is a StatelessWidget (Week 13)
/// because it only displays what it was given and never changes.
class BookedScreen extends StatelessWidget {
  const BookedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // WEEK 15 - Receiving route arguments.
    final appointment =
        ModalRoute.of(context)!.settings.arguments as Appointment;
    final state = AppScope.of(context);

    // Switches the bottom-bar tab and goes back. pop() (Week 15) removes this
    // screen, revealing the Shell with the tab we just selected.
    void leaveTo(AppTab tab) {
      state.selectTab(tab);
      Navigator.of(context).pop();
    }

    // WEEK 13 - Scaffold gives the screen its basic structure.
    return Scaffold(
      body: SafeArea(
        child: Center(
          // Scrolls on small phones or with Larger text instead of overflowing.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                const Center(
                  child: CircleAvatar(
                    radius: 42,
                    backgroundColor: AppColors.okBg,
                    child: Icon(Icons.check, size: 44, color: AppColors.okFg),
                  ),
                ),
                const Text(
                  'Booked!',
                  textAlign: TextAlign.center,
                  style: AppText.h1,
                ),
                const Text(
                  'Your appointment is confirmed.',
                  textAlign: TextAlign.center,
                  style: AppText.sub,
                ),
                // Reuses the same card as the Schedule tab, without buttons.
                AppointmentCard(appointment),
                FilledButton(
                  onPressed: () => leaveTo(AppTab.schedule),
                  child: const Text('View my schedule'),
                ),
                OutlinedButton(
                  onPressed: () => leaveTo(AppTab.home),
                  child: const Text('Back to home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
