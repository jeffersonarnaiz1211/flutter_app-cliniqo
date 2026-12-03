import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'book_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';

/// The signed-in app: one screen per tab above a bottom navigation bar.
/// Navigation hub (Week 15): the signed-in app is one Scaffold whose body
/// changes with the selected tab, under a bottom NavigationBar.
class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    // Number shown on the Alerts icon.
    final unread = state.unread;
    // The bell icon with a red count badge. Written as a function because it
    // is needed twice: selected and not selected.
    Widget bell(IconData icon) => Badge(
      isLabelVisible: unread > 0,
      backgroundColor: AppColors.badge,
      label: Text('$unread'),
      child: Icon(icon),
    );
    // The Android Back button returns to Home before leaving the app, the way
    // bottom-bar apps normally behave.
    return PopScope(
      // The Android back button returns to Home before leaving the app.
      canPop: state.tab == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) state.selectTab(AppTab.home);
      },
      child: Scaffold(
        // Each visit builds the screen again, so its data is fresh.
        // WEEK 15 - Switching tabs replaces the body. The key is the tab, so Flutter
        // builds the screen fresh and its data reloads on each visit.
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
        // WEEK 15 - The bottom bar. Its look comes from the theme.
        bottomNavigationBar: NavigationBar(
          selectedIndex: state.tab.index,
          // STATE CHANGE: tell AppState which tab was tapped.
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
