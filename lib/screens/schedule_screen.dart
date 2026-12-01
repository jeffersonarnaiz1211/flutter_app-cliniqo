import 'package:flutter/material.dart';

import '../core/models.dart';
import '../state/app_state.dart';
import '../widgets/appointment_card.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final _body = GlobalKey<AsyncBodyState<MyAppointments>>();

  Future<void> _refresh() async => _body.currentState?.reload();

  void _afterChange() {
    _refresh();
    AppScope.read(context).refreshUnread();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final past = state.showPastAppointments;
    return TabPage(
      title: 'My schedule',
      onRefresh: _refresh,
      children: [
        SegmentedTabs(
          labels: const ['Upcoming', 'Past'],
          selected: past ? 1 : 0,
          onChanged: (i) => setState(() => state.showPastAppointments = i == 1),
        ),
        AsyncBody<MyAppointments>(
          key: _body,
          load: state.api.myAppointments,
          builder: (context, mine) {
            final list = past ? mine.past : mine.upcoming;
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
                    key: ValueKey(a.id),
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
