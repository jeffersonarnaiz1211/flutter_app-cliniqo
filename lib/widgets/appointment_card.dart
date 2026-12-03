import 'package:flutter/material.dart';

import '../core/formats.dart';
import '../core/models.dart';
import '../theme.dart';
import 'common.dart';
import 'sheets.dart';

/// One appointment, used on Home, Schedule and the booking confirmation.
///
/// WEEK 16 - Stateful UI: tapping the card opens or closes a details line.
/// That open/closed flag is the only thing that changes, so it is kept in
/// this widget's State.
class AppointmentCard extends StatefulWidget {
  const AppointmentCard(this.appointment, {super.key, this.onChanged});

  final Appointment appointment;

  /// When set, Cancel and Reschedule are offered, and this runs after either.
  /// Past appointments and the confirmation page leave it null, which hides
  /// the buttons.
  final VoidCallback? onChanged;

  @override
  State<AppointmentCard> createState() => _AppointmentCardState();
}

class _AppointmentCardState extends State<AppointmentCard> {
  // Whether the details line is showing.
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.appointment;
    // WEEK 16 - GestureDetector turns a tap anywhere on the card into a
    // toggle. Buttons inside the card still receive their own taps first.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // STATE CHANGE: flip _open; setState makes Flutter rebuild and animate.
      onTap: () => setState(() => _open = !_open),
      child: Panel(
        outlined: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // WEEK 13/14 - Row lays out department, status and arrow
            // horizontally; Expanded gives the name all the leftover width so
            // long names wrap instead of overflowing.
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
                // WEEK 16 - Animation: the arrow turns half a circle when the
                // card opens, a hint that the card can be tapped.
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.expand_more,
                    size: 20,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
            Text(a.providerName, style: AppText.sub),
            Text(
              '${longDate(a.date)} · ${time12(a.time)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            // Only shown for cancelled visits that have a reason.
            if (a.status == 'Cancelled' && a.cancelReason.isNotEmpty)
              Text('Reason: ${a.cancelReason}', style: AppText.sub),
            // WEEK 16 - AnimatedSize smoothly grows and shrinks the card as
            // the details line appears and disappears.
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: _open
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Booking reference #${a.id}',
                        style: AppText.sub,
                      ),
                    )
                  // A zero-height box keeps the full width while closed.
                  : const SizedBox(width: double.infinity),
            ),
            if (widget.onChanged != null && a.isBooked) ..._actions(context),
          ],
        ),
      ),
    );
  }

  /// The Reschedule and Cancel buttons, or an explanation when it is too late.
  /// Why three cases: the server enforces a 24-hour cutoff, plus a short
  /// grace period for brand-new bookings, and the student should see which
  /// rule applies instead of a button that fails when pressed.
  List<Widget> _actions(BuildContext context) {
    final a = widget.appointment;

    // Case 1: inside the cutoff and past the grace period. Nothing can be
    // changed in the app any more.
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
      // Case 2: a new booking made inside the cutoff. It can only be cancelled
      // (not rescheduled) for a limited number of minutes.
      if (a.inGracePeriod) ...[
        const SizedBox(height: 8),
        Text(
          'New booking: you can still cancel for the next '
          '${a.graceMinutesLeft} min.',
          style: AppText.sub,
        ),
      ],
      const SizedBox(height: 10),
      // Wrap moves a button to the next line on narrow screens.
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          // Case 3 (normal): both buttons. Reschedule is hidden during the
          // grace period.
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

  /// Opens a sheet, and if the student completed it, confirms with a
  /// snackbar and asks the parent screen to reload its list.
  Future<void> _run(
    BuildContext context,
    Future<bool> Function(BuildContext, Appointment) sheet,
    String done,
  ) async {
    // Read these before the await, while the context is still valid.
    final messenger = ScaffoldMessenger.of(context);
    final changed = widget.onChanged;
    // The sheet returns false when the student backed out: do nothing then.
    if (!await sheet(context, widget.appointment)) return;
    messenger.showSnackBar(SnackBar(content: Text(done)));
    changed?.call();
  }
}
