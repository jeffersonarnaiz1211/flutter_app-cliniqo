import 'package:flutter/material.dart';

import 'screens/booked_screen.dart';
import 'screens/register_screen.dart';

// WEEK 15 - Navigation: the app's route map.
//
// Every pushed screen has one named route, so screens ask for "/register"
// instead of building each other directly. This keeps the screens independent
// and puts the whole navigation map in one place.
//
// The bottom-bar tabs are not routes: they live inside Shell and are switched
// with AppState.selectTab, because a tab switch should keep the bar on screen.
abstract final class Routes {
  /// Create-account form, opened from Sign In.
  static const String register = '/register';

  /// Booking confirmation. Needs an Appointment as the route argument.
  static const String booked = '/booked';
}

/// Registered with MaterialApp.routes. The home screen is chosen separately
/// (see _Root in main.dart) because it depends on whether the student is
/// signed in.
final Map<String, WidgetBuilder> appRoutes = {
  Routes.register: (_) => const RegisterScreen(),
  Routes.booked: (_) => const BookedScreen(),
};
