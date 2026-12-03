// Data returned by the Cliniqo API. Plain Dart, no Flutter imports.

typedef Json = Map<String, dynamic>;

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
String _str(Object? v) => v?.toString() ?? '';
Json _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};
List<T> _list<T>(Object? v, T Function(Json) parse) =>
    v is List ? v.map((e) => parse(_map(e))).toList() : <T>[];

/// The signed-in person. Models turn the server's JSON into typed Dart
/// objects, so the rest of the app never handles raw maps.
class User {
  const User({
    required this.id,
    required this.name,
    required this.firstName,
    required this.login,
    required this.role,
  });

  factory User.fromJson(Json j) => User(
    id: _int(j['id']),
    name: _str(j['name']),
    firstName: _str(j['firstName']),
    login: _str(j['login']),
    role: _str(j['role']),
  );

  final int id;
  final String name;
  final String firstName;
  final String login;
  final String role;

  bool get isStudent => role == 'student';
}

/// The clinic's current date and booking rules (GET /api/meta).
class Meta {
  const Meta({
    required this.today,
    required this.cutoffHours,
    required this.bookingDays,
  });

  factory Meta.fromJson(Json j) {
    final rules = _map(j['rules']);
    return Meta(
      today: _str(j['today']),
      cutoffHours: _int(rules['cutoffHours']),
      bookingDays: _int(rules['bookingDays']),
    );
  }

  /// "YYYY-MM-DD" in the clinic's time zone.
  final String today;
  final int cutoffHours;
  final int bookingDays;
}

/// A clinic department, such as General Medicine.
class Department {
  const Department({required this.id, required this.name});

  factory Department.fromJson(Json j) =>
      Department(id: _int(j['id']), name: _str(j['name']));

  final int id;
  final String name;
}

/// One free time with one provider.
class Slot {
  const Slot({
    required this.providerId,
    required this.providerName,
    required this.time,
  });

  factory Slot.fromJson(Json j) => Slot(
    providerId: _int(j['providerId']),
    providerName: _str(j['providerName']),
    time: _str(j['time']),
  );

  final int providerId;
  final String providerName;

  /// "HH:MM", 24-hour clock.
  final String time;
}

class SlotList {
  const SlotList({required this.slots, required this.why});

  factory SlotList.fromJson(Json j) =>
      SlotList(slots: _list(j['slots'], Slot.fromJson), why: _str(j['why']));

  final List<Slot> slots;

  /// Why the list is empty, when it is.
  final String why;
}

/// A booking. The server works out cutoffPassed and graceMinutesLeft, so the
/// app only displays the rules and never re-implements them.
class Appointment {
  const Appointment({
    required this.id,
    required this.date,
    required this.time,
    required this.status,
    required this.cancelReason,
    required this.providerId,
    required this.providerName,
    required this.department,
    required this.cutoffPassed,
    required this.graceMinutesLeft,
  });

  factory Appointment.fromJson(Json j) {
    final provider = _map(j['provider']);
    return Appointment(
      id: _int(j['id']),
      date: _str(j['date']),
      time: _str(j['time']),
      status: _str(j['status']),
      cancelReason: _str(j['cancelReason']),
      providerId: _int(provider['id']),
      providerName: _str(provider['name']),
      department: _str(provider['department']),
      cutoffPassed: j['cutoffPassed'] == true,
      graceMinutesLeft: _int(j['graceMinutesLeft']),
    );
  }

  final int id;
  final String date;
  final String time;
  final String status;
  final String cancelReason;
  final int providerId;
  final String providerName;
  final String department;
  final bool cutoffPassed;
  final int graceMinutesLeft;

  bool get isBooked => status == 'Booked';

  /// Inside the 24-hour window, but a brand new booking can still be cancelled.
  bool get inGracePeriod => isBooked && cutoffPassed && graceMinutesLeft > 0;

  /// Too late to cancel or reschedule.
  bool get isLocked => isBooked && cutoffPassed && graceMinutesLeft <= 0;
}

/// Upcoming and past appointments, as returned in one request.
class MyAppointments {
  const MyAppointments({required this.upcoming, required this.past});

  factory MyAppointments.fromJson(Json j) => MyAppointments(
    upcoming: _list(j['upcoming'], Appointment.fromJson),
    past: _list(j['past'], Appointment.fromJson),
  );

  final List<Appointment> upcoming;
  final List<Appointment> past;
}

/// One notification.
class Notice {
  const Notice({
    required this.type,
    required this.title,
    required this.body,
    required this.read,
  });

  factory Notice.fromJson(Json j) => Notice(
    type: _str(j['type']),
    title: _str(j['title']),
    body: _str(j['body']),
    read: j['read'] == true,
  );

  final String type;
  final String title;
  final String body;
  final bool read;

  bool get isReminder => type == 'reminder';
}

/// The notification list plus the unread count for the badge.
class Inbox {
  const Inbox({required this.unread, required this.notices});

  factory Inbox.fromJson(Json j) => Inbox(
    unread: _int(j['unread']),
    notices: _list(j['notifications'], Notice.fromJson),
  );

  final int unread;
  final List<Notice> notices;
}
