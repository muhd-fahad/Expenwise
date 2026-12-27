import 'package:shared_preferences/shared_preferences.dart';

class PreferencesDataSource {
  final SharedPreferencesAsync _preferences;

  const PreferencesDataSource(this._preferences);

  // String

  Future<String?> getString(String key) {
    return _preferences.getString(key);
  }

  Future<void> setString(String key, String value) {
    return _preferences.setString(key, value);
  }

  // Boolean

  Future<bool?> getBool(String key) {
    return _preferences.getBool(key);
  }

  Future<void> setBool(String key, bool value) {
    return _preferences.setBool(key, value);
  }

  // Integer

  Future<int?> getInt(String key) {
    return _preferences.getInt(key);
  }

  Future<void> setInt(String key, int value) {
    return _preferences.setInt(key, value);
  }

  // Double

  Future<double?> getDouble(String key) {
    return _preferences.getDouble(key);
  }

  Future<void> setDouble(String key, double value) {
    return _preferences.setDouble(key, value);
  }

  // String list

  Future<List<String>?> getStringList(String key) {
    return _preferences.getStringList(key);
  }

  Future<void> setStringList(String key, List<String> value) {
    return _preferences.setStringList(key, value);
  }

  // Remove a preference

  Future<void> remove(String key) {
    return _preferences.remove(key);
  }
}
