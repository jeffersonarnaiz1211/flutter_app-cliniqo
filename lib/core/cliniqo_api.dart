import 'api_client.dart';
import 'models.dart';

/// One method for every server endpoint the student app uses.
class CliniqoApi {
  CliniqoApi(this.client);

  final ApiClient client;

  // Each method below is one server endpoint. Screens never build URLs or JSON
  // themselves, so a change to the server touches only this file.
  Future<User> login(String login, String password) async => _user(
    await client.post('/auth/login', {'login': login, 'password': password}),
  );

  Future<User> register({
    required String firstName,
    required String lastName,
    required String studentNumber,
    required String password,
    required String confirmPassword,
  }) async => _user(
    await client.post('/auth/register', {
      'firstName': firstName,
      'lastName': lastName,
      'studentNumber': studentNumber,
      'password': password,
      'confirmPassword': confirmPassword,
    }),
  );

  Future<User> me() async => _user(await client.get('/auth/me'));

  /// Signs out. The local session is removed even if the server is unreachable.
  Future<void> logout() async {
    try {
      await client.post('/auth/logout');
    } on ApiException {
      // Nothing else to do.
    } finally {
      await client.clearSession();
    }
  }

  Future<Meta> meta() async => Meta.fromJson(await client.get('/meta'));

  Future<List<Department>> departments() async {
    final data = await client.get('/departments');
    return (data['departments'] as List)
        .map((e) => Department.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<SlotList> departmentSlots(int departmentId, String date) async =>
      SlotList.fromJson(
        await client.get('/slots?departmentId=$departmentId&date=$date'),
      );

  /// Free times of one provider, counting the appointment being moved as free.
  Future<SlotList> rescheduleSlots(
    int providerId,
    String date,
    int appointmentId,
  ) async => SlotList.fromJson(
    await client.get(
      '/slots?providerId=$providerId&date=$date'
      '&ignoreAppointmentId=$appointmentId',
    ),
  );

  Future<MyAppointments> myAppointments() async =>
      MyAppointments.fromJson(await client.get('/appointments/mine'));

  Future<Appointment> book({
    required int providerId,
    required String date,
    required String time,
  }) async => _appointment(
    await client.post('/appointments', {
      'providerId': providerId,
      'date': date,
      'time': time,
    }),
  );

  Future<Appointment> cancel(int id, String reason) async => _appointment(
    await client.post('/appointments/$id/cancel', {'reason': reason}),
  );

  Future<Appointment> reschedule(int id, String date, String time) async =>
      _appointment(
        await client.post('/appointments/$id/reschedule', {
          'date': date,
          'time': time,
        }),
      );

  Future<Inbox> notifications() async =>
      Inbox.fromJson(await client.get('/notifications'));

  Future<void> markAllRead() => client.post('/notifications/read-all');

  User _user(Json data) =>
      User.fromJson((data['user'] as Map).cast<String, dynamic>());

  Appointment _appointment(Json data) => Appointment.fromJson(
    (data['appointment'] as Map).cast<String, dynamic>(),
  );
}
