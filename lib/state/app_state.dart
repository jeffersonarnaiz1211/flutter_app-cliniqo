import 'package:flutter/widgets.dart';

import '../core/api_client.dart';
import '../core/cliniqo_api.dart';
import '../core/models.dart';

enum SessionStatus { starting, unreachable, signedOut, signedIn }

/// The bottom navigation tabs, in display order.
enum AppTab { home, book, schedule, notifications, profile }

/// State shared by all screens.
class AppState extends ChangeNotifier {
  AppState(this.api) {
    api.client.onSessionExpired = _handleSignedOut;
  }

  static const String _largeTextKey = 'cliniqo_large_text';
  static const String staffMessage =
      'Staff, providers and admins sign in on the clinic website (/admin).';

  final CliniqoApi api;

  SessionStatus status = SessionStatus.starting;
  String startError = '';
  User? me;
  Meta? meta;
  List<Department> departments = [];
  int unread = 0;
  bool largeText = false;
  AppTab tab = AppTab.home;

  // Choices that survive switching tabs.
  int? bookDepartmentId;
  String? bookDate;
  bool showPastAppointments = false;
  int noticeFilter = 0;

  /// Reopens the saved session, if there is one.
  Future<void> start() async {
    status = SessionStatus.starting;
    notifyListeners();
    largeText = await api.client.store.read(_largeTextKey) == '1';
    await api.client.restoreSession();
    if (!api.client.hasSession) return _handleSignedOut();
    try {
      final user = await api.me();
      if (!user.isStudent) {
        await api.logout();
        return _handleSignedOut();
      }
      _handleSignedIn(user);
    } on ApiException catch (e) {
      if (e.status == 401 || e.status == 403) return _handleSignedOut();
      // Keep the session and let the student retry.
      _handleUnreachable(e.message);
    } catch (_) {
      _handleUnreachable('Something went wrong. Please try again.');
    }
  }

  Future<void> login(String login, String password) async {
    final user = await api.login(login, password);
    if (!user.isStudent) {
      await api.logout();
      throw const ApiException(staffMessage);
    }
    _handleSignedIn(user);
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String studentNumber,
    required String password,
    required String confirmPassword,
  }) async {
    _handleSignedIn(
      await api.register(
        firstName: firstName,
        lastName: lastName,
        studentNumber: studentNumber,
        password: password,
        confirmPassword: confirmPassword,
      ),
    );
  }

  Future<void> logout() async {
    await api.logout();
    _handleSignedOut();
  }

  /// Loads the clinic date, booking rules and departments.
  Future<void> loadCatalog() async {
    final results = await Future.wait([api.meta(), api.departments()]);
    meta = results[0] as Meta;
    departments = results[1] as List<Department>;
    notifyListeners();
  }

  Future<void> refreshUnread() async {
    try {
      setUnread((await api.notifications()).unread);
    } on ApiException {
      // The badge is optional.
    }
  }

  void setUnread(int value) {
    if (unread == value) return;
    unread = value;
    notifyListeners();
  }

  void selectTab(AppTab value) {
    if (tab == value) return;
    tab = value;
    notifyListeners();
  }

  Future<void> setLargeText(bool value) async {
    largeText = value;
    notifyListeners();
    await api.client.store.write(_largeTextKey, value ? '1' : '0');
  }

  void _handleUnreachable(String message) {
    startError = message;
    status = SessionStatus.unreachable;
    notifyListeners();
  }

  void _handleSignedIn(User user) {
    me = user;
    tab = AppTab.home;
    status = SessionStatus.signedIn;
    notifyListeners();
  }

  void _handleSignedOut() {
    me = null;
    meta = null;
    departments = [];
    unread = 0;
    tab = AppTab.home;
    bookDepartmentId = null;
    bookDate = null;
    showPastAppointments = false;
    noticeFilter = 0;
    status = SessionStatus.signedOut;
    notifyListeners();
  }
}

/// Makes [AppState] available to every screen and rebuilds them when it changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  /// Use in `build`: the widget rebuilds when the state changes.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Use in `initState` and callbacks: no rebuild subscription.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
