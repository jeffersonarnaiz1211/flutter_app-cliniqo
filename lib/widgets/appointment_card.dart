import 'package:flutter/material.dart';

import '../core/formats.dart';
import '../core/models.dart';
import '../theme.dart';
import 'common.dart';
import 'sheets.dart';

class AppointmentCard extends StatelessWidget {
  const AppointmentCard(this.appointment, {super.key, this.onChanged});

  final Appointment appointment;

  /// When set, Cancel and Reschedule are offered, and this runs after either.
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    return Panel(
      outlined: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  a.department.isEmpty ? 'Clinic' : a.department,
                  style: AppText.h3,
                ),
              ),
              const SizedBox(width: 10),
              StatusPill(a.status),
            ],
          ),
          Text(a.providerName, style: AppText.sub),
          Text(
            '${longDate(a.date)} · ${time12(a.time)}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (a.status == 'Cancelled' && a.cancelReason.isNotEmpty)
            Text('Reason: ${a.cancelReason}', style: AppText.sub),
          if (onChanged != null && a.isBooked) ..._actions(context),
        ],
      ),
    );
  }

  List<Widget> _actions(BuildContext context) {
    final a = appointment;
    if (a.isLocked) {
      return const [
        SizedBox(height: 8),
        StatusPill('Cutoff passed'),
        SizedBox(height: 4),
        Text(
          'Cancel unavailable. Please contact the clinic.',
          style: AppText.sub,
        ),
      ];
    }
    const compact = Size(0, 40);
    return [
      if (a.inGracePeriod) ...[
        const SizedBox(height: 8),
        Text(
          'New booking: you can still cancel for the next '
          '${a.graceMinutesLeft} min.',
          style: AppText.sub,
        ),
      ],
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (!a.inGracePeriod)
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: compact),
              onPressed: () => _run(
                context,
                showRescheduleSheet,
                'Appointment rescheduled.',
              ),
              child: const Text('Reschedule'),
            ),
          OutlinedButton(
            style: dangerButtonStyle.copyWith(
              minimumSize: const WidgetStatePropertyAll(compact),
            ),
            onPressed: () =>
                _run(context, showCancelSheet, 'Appointment cancelled.'),
            child: const Text('Cancel'),
          ),
        ],
      ),
    ];
  }

  Future<void> _run(
    BuildContext context,
    Future<bool> Function(BuildContext, Appointment) sheet,
    String done,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final changed = onChanged;
    if (!await sheet(context, appointment)) return;
    messenger.showSnackBar(SnackBar(content: Text(done)));
    changed?.call();
  }
}
