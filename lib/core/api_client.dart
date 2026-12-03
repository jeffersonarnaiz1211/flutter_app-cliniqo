import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'key_value_store.dart';
import 'models.dart';

/// An error with a message that is safe to show to the student.
class ApiException implements Exception {
  const ApiException(this.message, {this.status = 0, this.field});

  final String message;

  /// HTTP status, or 0 when the server could not be reached.
  final int status;

  /// Name of the form field the server rejected, if any.
  final String? field;

  bool get isOffline => status == 0;

  @override
  String toString() => message;
}

/// Talks to the Cliniqo server.
///
/// The server signs users in with a cookie, which a browser handles by itself.
/// Here we keep that cookie in [KeyValueStore] and send it back on each request,
/// so the server needs no changes.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.store,
    this.timeout = const Duration(seconds: 70),
  }) : _base = baseUrl.replaceAll(RegExp(r'/+$'), '');

  static const String cookieName = 'cliniqo_token';
  static const String _tokenKey = 'cliniqo_session';
  static const String _offline =
      'You look offline. Check your connection and try again.';
  static const String _generic = 'Something went wrong. Please try again.';

  final String _base;
  final KeyValueStore store;

  /// Long enough for a sleeping free-tier server to wake up.
  final Duration timeout;

  final HttpClient _http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15);

  String? _token;

  /// Called when the server says a signed-in session is no longer valid.
  void Function()? onSessionExpired;

  bool get hasSession => _token != null;

  Future<void> restoreSession() async => _token = await store.read(_tokenKey);

  Future<void> clearSession() => _setToken(null);

  Future<void> _setToken(String? token) async {
    _token = token;
    await store.write(_tokenKey, token);
  }

  Future<Json> get(String path) => _send('GET', path);

  Future<Json> post(String path, [Json? body]) =>
      _send('POST', path, body ?? <String, dynamic>{});

  /// Sends one request and turns every outcome into either a JSON map or an
  /// ApiException with a message the student can read.
  Future<Json> _send(String method, String path, [Json? body]) async {
    // Remember which session this request belongs to (see the 401 check below).
    final sentToken = _token;
    HttpClientRequest? request;
    final int status;
    final String text;
    final List<Cookie> cookies;
    try {
      Future<(int, String, List<Cookie>)> exchange() async {
        final req = await _http.openUrl(method, Uri.parse('$_base/api$path'));
        request = req;
        req.followRedirects = false;
        // The server rejects changes that do not carry this header.
        req.headers.set('X-Requested-With', 'cliniqo');
        if (sentToken != null) {
          req.cookies.add(Cookie(cookieName, sentToken));
        }
        if (body != null) {
          final bytes = utf8.encode(jsonEncode(body));
          req.headers.contentType = ContentType.json;
          req.contentLength = bytes.length;
          req.add(bytes);
        }
        final res = await req.close();
        final content = await res.transform(utf8.decoder).join();
        return (res.statusCode, content, res.cookies);
      }

      (status, text, cookies) = await exchange().timeout(timeout);
    } on TimeoutException {
      // ERROR HANDLING: the server did not answer in time.
      request?.abort();
      throw const ApiException(
        'The clinic server took too long to answer. Please try again.',
      );
    } on IOException {
      // ERROR HANDLING: no connection at all (offline, wrong address, server off).
      throw const ApiException(_offline);
    } on FormatException {
      throw const ApiException(_generic);
    }

    Json? data;
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map) data = decoded.cast<String, dynamic>();
    } on FormatException {
      // Not JSON, for example an error page from a proxy.
    }

    // Success is any 2xx status.
    final ok = status >= 200 && status < 300;
    if (ok) {
      for (final c in cookies.where((c) => c.name == cookieName)) {
        await _setToken(c.value.isEmpty ? null : c.value);
      }
      // A success with no readable body is treated as an error.
      if (data == null) throw ApiException(_generic, status: status);
      return data;
    }

    // Ignore a late 401 that belongs to an older session.
    if (status == 401 &&
        sentToken != null &&
        sentToken == _token &&
        path != '/auth/login') {
      await _setToken(null);
      onSessionExpired?.call();
    }
    final message = data?['error'];
    throw ApiException(
      message is String ? message : _generic,
      status: status,
      field: data?['field'] as String?,
    );
  }

  void close() => _http.close(force: true);
}
