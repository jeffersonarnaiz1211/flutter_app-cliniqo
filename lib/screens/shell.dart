import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'book_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';

/// The signed-in app: one screen per tab above a bottom navigation bar.
class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final unread = state.unread;
    Widget bell(IconData icon) => Badge(
      isLabelVisible: unread > 0,
      backgroundColor: AppColors.badge,
      label: Text('$unread'),
      child: Icon(icon),
    );
    return PopScope(
      // The Android back button returns to Home before leaving the app.
      canPop: state.tab == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) state.selectTab(AppTab.home);
      },
      child: Scaffold(
        // Each visit builds the screen again, so its data is fresh.
        body: KeyedSubtree(
          key: ValueKey(state.tab),
          child: switch (state.tab) {
            AppTab.home => const HomeScreen(),
            AppTab.book => const BookScreen(),
            AppTab.schedule => const ScheduleScreen(),
            AppTab.notifications => const NotificationsScreen(),
            AppTab.profile => const ProfileScreen(),
          },
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: state.tab.index,
          onDestinationSelected: (i) => state.selectTab(AppTab.values[i]),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.edit_calendar_outlined),
              selectedIcon: Icon(Icons.edit_calendar),
              label: 'Book',
            ),
            const NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today),
              label: 'Schedule',
            ),
            NavigationDestination(
              icon: bell(Icons.notifications_outlined),
              selectedIcon: bell(Icons.notifications),
              label: 'Alerts',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
