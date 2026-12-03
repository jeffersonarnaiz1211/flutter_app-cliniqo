import 'package:cliniqo/core/formats.dart';
import 'package:cliniqo/core/models.dart';
import 'package:cliniqo/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

Appointment _appointment({
  String status = 'Booked',
  bool cutoffPassed = false,
  int grace = 0,
}) => Appointment.fromJson({
  'id': 7,
  'date': '2026-10-12',
  'time': '13:30',
  'status': status,
  'provider': {'id': 3, 'name': 'Dr. Reyes', 'department': 'General Medicine'},
  'cutoffPassed': cutoffPassed,
  'graceMinutesLeft': grace,
});

void main() {
  test('dates and times read like the web app', () {
    expect(longDate('2026-10-12'), 'Mon, Oct 12');
    expect(time12('00:00'), '12:00 AM');
    expect(time12('09:30'), '9:30 AM');
    expect(time12('12:00'), '12:00 PM');
    expect(time12('13:30'), '1:30 PM');
  });

  test('adding days crosses months and years', () {
    expect(addDays('2026-12-31', 1), '2027-01-01');
    expect(addDays('2028-02-28', 1), '2028-02-29');
    expect(addDays('2026-10-12', 30), '2026-11-11');
  });

  test('an appointment is read from the server response', () {
    final a = _appointment();
    expect(a.providerName, 'Dr. Reyes');
    expect(a.cancelReason, '');
    expect(a.isLocked, false);
  });

  test('the 24-hour cutoff and new-booking grace are told apart', () {
    final grace = _appointment(cutoffPassed: true, grace: 90);
    expect(grace.inGracePeriod, true);
    expect(grace.isLocked, false);

    final locked = _appointment(cutoffPassed: true);
    expect(locked.inGracePeriod, false);
    expect(locked.isLocked, true);

    expect(
      _appointment(status: 'Completed', cutoffPassed: true).isLocked,
      false,
    );
  });

  // WEEK 15 - validator functions are plain Dart, so they are tested directly.
  test('validators match the server rules', () {
    expect(studentNumber('2024-00123'), null);
    expect(studentNumber('424005074'), null);
    expect(studentNumber('2024-123') == null, false);
    expect(studentNumber('  ') == null, false);
    expect(newPassword('Passw0rdx'), null);
    expect(newPassword('short1') == null, false);
    expect(newPassword('onlyletters') == null, false);
    expect(newPassword('12345678') == null, false);
    expect(personName('First name')("Ana-Marie O'Neil"), null);
    expect(personName('First name')('R2D2') == null, false);
    expect(notEmpty('x')(' ') == null, false);
    expect(sameAs(() => 'abc12345')('abc12345'), null);
    expect(sameAs(() => 'abc12345')('abc12346'), 'Passwords do not match.');
  });
}
