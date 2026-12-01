import 'package:flutter/material.dart';

import '../core/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/appointment_card.dart';

/// Confirmation shown after a successful booking.
class BookedScreen extends StatelessWidget {
  const BookedScreen(this.appointment, {super.key});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    void leaveTo(AppTab tab) {
      state.selectTab(tab);
      Navigator.of(context).pop();
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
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
