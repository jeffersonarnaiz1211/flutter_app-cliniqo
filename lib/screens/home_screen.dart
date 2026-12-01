import 'package:flutter/material.dart';

import '../core/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/appointment_card.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _body = GlobalKey<AsyncBodyState<MyAppointments>>();

  @override
  void initState() {
    super.initState();
    AppScope.read(context).refreshUnread();
  }

  Future<void> _refresh() async {
    await Future.wait([
      AppScope.read(context).refreshUnread(),
      _body.currentState?.reload() ?? Future<void>.value(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return TabPage(
      subtitle: 'Hello,',
      title: state.me?.firstName ?? '',
      onRefresh: _refresh,
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Need a check-up?', style: AppText.h3),
              const SizedBox(height: 4),
              const Text(
                'Pick a department, a day and a time.',
                style: AppText.sub,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => state.selectTab(AppTab.book),
                child: const Text('Book an appointment'),
              ),
            ],
          ),
        ),
        Row(
          children: [
            const Expanded(child: Text('Next appointment', style: AppText.h2)),
            TextButton(
              onPressed: () => state.selectTab(AppTab.schedule),
              child: const Text('See all'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        AsyncBody<MyAppointments>(
          key: _body,
          load: state.api.myAppointments,
          builder: (context, mine) => mine.upcoming.isEmpty
              ? const EmptyBox('No upcoming appointments yet.')
              : AppointmentCard(mine.upcoming.first, onChanged: _refresh),
        ),
      ],
    );
  }
}
