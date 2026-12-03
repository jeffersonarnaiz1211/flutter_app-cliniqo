import 'package:flutter/material.dart';

import '../core/models.dart';
import '../state/app_state.dart';
import '../widgets/appointment_card.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';

/// The Schedule tab: Upcoming and Past appointments.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  // Lets pull-to-refresh and the card buttons reload the list.
  final _body = GlobalKey<AsyncBodyState<MyAppointments>>();

  /// Reloads the list from the server.
  Future<void> _refresh() async => _body.currentState?.reload();

  /// After a cancel or reschedule: reload the list, and refresh the Alerts
  /// badge because the server adds a notification.
  void _afterChange() {
    _refresh();
    AppScope.read(context).refreshUnread();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    // Which tab is open is kept in AppState so it is remembered when the student
    // switches to another tab and back.
    final past = state.showPastAppointments;
    return TabPage(
      title: 'My schedule',
      onRefresh: _refresh,
      children: [
        // Upcoming / Past switch.
        SegmentedTabs(
          labels: const ['Upcoming', 'Past'],
          selected: past ? 1 : 0,
          // STATE CHANGE: switch tab and rebuild.
          onChanged: (i) => setState(() => state.showPastAppointments = i == 1),
        ),
        AsyncBody<MyAppointments>(
          key: _body,
          load: state.api.myAppointments,
          // Both lists come from one request; the tab only chooses which to show.
          builder: (context, mine) {
            final list = past ? mine.past : mine.upcoming;
            // WEEK 17 - Empty state: tell the student what to do next.
            if (list.isEmpty) {
              return EmptyBox(
                past
                    ? 'No past appointments yet.'
                    : 'Nothing booked. Tap Book to schedule a visit.',
              );
            }
            return Column(
              children: [
                for (final a in list)
                  AppointmentCard(
                    a,
                    // A key per appointment keeps each card's open/closed state attached to
                    // the right appointment when the list changes.
                    key: ValueKey(a.id),
                    // Past appointments are read-only: no buttons.
                    onChanged: past ? null : _afterChange,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
