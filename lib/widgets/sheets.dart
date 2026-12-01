import 'package:flutter/material.dart';

import '../core/formats.dart';
import '../core/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'async_body.dart';
import 'common.dart';
import 'form_field.dart';
import 'pickers.dart';

/// Shows a bottom sheet that cannot be swiped away by accident while saving.
Future<T?> _showSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    builder: (context) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        22,
        20,
        22 +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: child,
    ),
  );
}

/// Returns the new appointment, or null if the student backed out.
Future<Appointment?> showConfirmSheet(
  BuildContext context, {
  required Slot slot,
  required String department,
  required String date,
  required VoidCallback onSlotTaken,
}) => _showSheet<Appointment>(
  context,
  _ConfirmSheet(
    slot: slot,
    department: department,
    date: date,
    onSlotTaken: onSlotTaken,
  ),
);

/// Returns true when the appointment was cancelled.
Future<bool> showCancelSheet(BuildContext context, Appointment a) async =>
    await _showSheet<bool>(context, _CancelSheet(a)) ?? false;

/// Returns true when the appointment was moved.
Future<bool> showRescheduleSheet(BuildContext context, Appointment a) async =>
    await _showSheet<bool>(context, _RescheduleSheet(a)) ?? false;

/// Shared "saving / error" handling for the sheets.
mixin _Submitting<W extends StatefulWidget> on State<W> {
  bool busy = false;
  String? error;

  /// Runs [action] and closes the sheet with its result.
  Future<void> submit<T>(
    Future<T> Function() action, {
    void Function(Object error)? onError,
  }) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await action();
      if (mounted) Navigator.of(context).pop(result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = errorMessage(e);
      });
      onError?.call(e);
    }
  }

  Widget sheetBody(String title, List<Widget> children) {
    return PopScope(
      canPop: !busy,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(title, style: AppText.h2),
          ...children,
        ],
      ),
    );
  }

  Widget closeButton(String label) => OutlinedButton(
    onPressed: busy ? null : () => Navigator.of(context).pop(),
    child: Text(label),
  );
}

class _ConfirmSheet extends StatefulWidget {
  const _ConfirmSheet({
    required this.slot,
    required this.department,
    required this.date,
    required this.onSlotTaken,
  });

  final Slot slot;
  final String department;
  final String date;
  final VoidCallback onSlotTaken;

  @override
  State<_ConfirmSheet> createState() => _ConfirmSheetState();
}

class _ConfirmSheetState extends State<_ConfirmSheet> with _Submitting {
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cutoff = state.meta?.cutoffHours ?? 24;
    final message = error;
    return sheetBody('Confirm booking', [
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.department, style: AppText.h3),
            Text(widget.slot.providerName, style: AppText.sub),
            Text(
              '${longDate(widget.date)} · ${time12(widget.slot.time)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      Text(
        'You can cancel or reschedule up to $cutoff hours before your visit.',
        style: AppText.sub,
      ),
      if (message != null) ErrorBox(message),
      FilledButton(
        onPressed: busy
            ? null
            : () => submit(
                () => state.api.book(
                  providerId: widget.slot.providerId,
                  date: widget.date,
                  time: widget.slot.time,
                ),
                onError: (e) => widget.onSlotTaken(),
              ),
        child: BusyLabel('Confirm', busy: busy),
      ),
      closeButton('Back'),
    ]);
  }
}

class _CancelSheet extends StatefulWidget {
  const _CancelSheet(this.appointment);

  final Appointment appointment;

  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<_CancelSheet> with _Submitting {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = AppScope.of(context).api;
    final message = error;
    return sheetBody('Cancel this appointment?', [
      const Text(
        'The time will be released for other students.',
        style: AppText.sub,
      ),
      LabeledField(
        label: 'Reason (optional)',
        controller: _reason,
        maxLength: 120, // the server's limit
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
      ),
      if (message != null) ErrorBox(message),
      OutlinedButton(
        style: dangerButtonStyle,
        onPressed: busy
            ? null
            : () => submit(() async {
                await api.cancel(widget.appointment.id, _reason.text.trim());
                return true;
              }),
        child: BusyLabel('Yes, cancel it', busy: busy),
      ),
      closeButton('Keep it'),
    ]);
  }
}

class _RescheduleSheet extends StatefulWidget {
  const _RescheduleSheet(this.appointment);

  final Appointment appointment;

  @override
  State<_RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<_RescheduleSheet> with _Submitting {
  String? _date;
  String? _time;

  /// Increased to reload the times after a failed attempt.
  int _version = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final message = error;
    return sheetBody('Reschedule', [
      AsyncBody<Meta>(
        load: () async {
          await state.loadCatalog();
          return state.meta!;
        },
        builder: (context, meta) {
          final current = widget.appointment.date;
          final date =
              _date ??
              (current.compareTo(meta.today) < 0 ? meta.today : current);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              DateChips(
                today: meta.today,
                days: meta.bookingDays,
                selected: date,
                onSelected: (d) {
                  if (busy) return;
                  setState(() {
                    _date = d;
                    _time = null;
                    error = null;
                  });
                },
              ),
              AsyncBody<SlotList>(
                key: ValueKey('$date/$_version'),
                load: () => state.api.rescheduleSlots(
                  widget.appointment.providerId,
                  date,
                  widget.appointment.id,
                ),
                builder: (context, list) => list.slots.isEmpty
                    ? EmptyBox(list.why.isEmpty ? 'No free slots.' : list.why)
                    : SlotGrid(
                        slots: list.slots,
                        selectedTime: _time,
                        showProvider: false,
                        onSelected: (slot) {
                          if (busy) return;
                          setState(() {
                            _date = date;
                            _time = slot.time;
                          });
                        },
                      ),
              ),
            ],
          );
        },
      ),
      if (message != null) ErrorBox(message),
      FilledButton(
        onPressed: busy || _date == null || _time == null
            ? null
            : () => submit(
                () async {
                  await state.api.reschedule(
                    widget.appointment.id,
                    _date!,
                    _time!,
                  );
                  return true;
                },
                onError: (e) => setState(() {
                  _time = null;
                  _version++;
                }),
              ),
        child: BusyLabel('Confirm new time', busy: busy),
      ),
      closeButton('Close'),
    ]);
  }
}
