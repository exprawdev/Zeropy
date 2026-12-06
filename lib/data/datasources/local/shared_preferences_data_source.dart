
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'local_data_source.dart';

class SharedPreferencesDataSource implements LocalDataSource {
  SharedPreferencesDataSource(this.preferences);

  final SharedPreferences preferences;

  @override
  Future<void> saveString(String key, String value) async {
    await preferences.setString(key, value);
  }

  @override
  Future<String?> getString(String key) async {
    return preferences.getString(key);
  }

  @override
  Future<void> saveBool(String key, bool value) async {
    await preferences.setBool(key, value);
  }

  @override
  Future<bool?> getBool(String key) async {
    return preferences.getBool(key);
  }

  @override
  Future<void> saveJson(
    String key,
    Map<String, dynamic> value,
  ) async {
    final encodedValue = jsonEncode(value);
    await preferences.setString(key, encodedValue);
  }

  @override
  Future<Map<String, dynamic>?> getJson(String key) async {
    final encodedValue = preferences.getString(key);

    if (encodedValue == null || encodedValue.isEmpty) {
      return null;
    }

    try {
      final decodedValue = jsonDecode(encodedValue);

      if (decodedValue is Map<String, dynamic>) {
        return decodedValue;
      }

      if (decodedValue is Map) {
        return Map<String, dynamic>.from(decodedValue);
      }

      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> remove(String key) async {
    await preferences.remove(key);
  }

  @override
  Future<void> clear() async {
    await preferences.clear();
  }
}
