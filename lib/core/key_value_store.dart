/// Small on-device storage for the session token and preferences.
abstract class KeyValueStore {
  Future<String?> read(String key);

  /// A null [value] removes the key.
  Future<void> write(String key, String? value);
}

/// Forgets everything when the app closes. Used by tests.
class MemoryStore implements KeyValueStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      _data.remove(key);
    } else {
      _data[key] = value;
    }
  }
}
