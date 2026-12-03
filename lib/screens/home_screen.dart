import 'package:flutter/material.dart';

import '../core/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/appointment_card.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';

/// The Home tab: a greeting, a shortcut to booking and the next appointment.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Lets pull-to-refresh reload the appointment without rebuilding the page.
  final _body = GlobalKey<AsyncBodyState<MyAppointments>>();

  // WEEK 16 - Lifecycle: runs once when the tab opens. The tab is rebuilt on
  // every visit (see Shell), so the alerts badge is refreshed each time.
  @override
  void initState() {
    super.initState();
    AppScope.read(context).refreshUnread();
  }

  /// Pull-to-refresh and "after a change": reload the badge and the list
  /// together, so the page finishes refreshing only when both are done.
  Future<void> _refresh() async {
    await Future.wait([
      AppScope.read(context).refreshUnread(),
      _body.currentState?.reload() ?? Future<void>.value(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    // AppScope.of subscribes this widget to the shared state, so it rebuilds
    // when the state (for example the student's name) changes.
    final state = AppScope.of(context);
    // WEEK 13 - TabPage is a reusable Scaffold-like layout used by every tab.
    return TabPage(
      subtitle: 'Hello,',
      title: state.me?.firstName ?? '',
      onRefresh: _refresh,
      children: [
        // WEEK 14 - Stack: layers widgets on top of each other. Here a large
        // faint cross icon sits behind the text as decoration.
        // clipBehavior cuts off the part of the icon that sticks out of the
        // rounded corners.
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              // WEEK 14 - Positioned places a Stack child at exact offsets.
              // Negative values push the icon partly outside the card.
              Positioned(
                right: -14,
                bottom: -18,
                // Purely decorative, so hidden from screen readers.
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.local_hospital,
                    size: 120,
                    color: AppColors.ink.withValues(alpha: 0.08),
                  ),
                ),
              ),
              // The only non-positioned child, so it decides the Stack's size.
              Padding(
                padding: const EdgeInsets.all(16),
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
                      // Switches the bottom-bar tab (no new screen is pushed).
                      onPressed: () => state.selectTab(AppTab.book),
                      child: const Text('Book an appointment'),
                    ),
                  ],
                ),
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
        // AsyncBody shows a loading placeholder, an error with a retry button,
        // or the data. Why: every screen that loads from the server needs the
        // same three states, so they are written once.
        AsyncBody<MyAppointments>(
          key: _body,
          load: state.api.myAppointments,
          // WEEK 17 - Empty state: a friendly message instead of a blank space
          // when there is nothing to show yet.
          builder: (context, mine) => mine.upcoming.isEmpty
              ? const EmptyBox('No upcoming appointments yet.')
              : AppointmentCard(mine.upcoming.first, onChanged: _refresh),
        ),
      ],
    );
  }
}
