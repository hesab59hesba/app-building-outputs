import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction over the persistence layer. The app currently uses
/// [LocalDataStore] (on-device, survives restarts), but the interface is
/// all that would change to plug in a remote server later.
abstract class DataStore {
  Future<Map<String, dynamic>?> load();
  Future<void> save(Map<String, dynamic> data);
}

/// Keeps data in RAM only — used by the widget smoke test.
class InMemoryDataStore implements DataStore {
  Map<String, dynamic>? _data;

  @override
  Future<Map<String, dynamic>?> load() async => _data == null
      ? null
      : Map<String, dynamic>.from(_data! as Map);

  @override
  Future<void> save(Map<String, dynamic> data) async {
    _data = Map<String, dynamic>.from(data);
  }
}

/// Persists the whole app state as a single JSON blob on the device.
class LocalDataStore implements DataStore {
  static const String _key = 'tawasol_data_v1';

  @override
  Future<Map<String, dynamic>?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return null;
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(data));
    } catch (_) {
      // Persistence failures are non-fatal: the app keeps working in RAM.
    }
  }
}
