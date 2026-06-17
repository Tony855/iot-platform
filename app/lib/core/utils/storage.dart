import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class Storage {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('Storage not initialized. Call Storage.init() first.');
    }
    return _prefs!;
  }

  static Future<bool> setString(String key, String value) async {
    return await prefs.setString(key, value);
  }

  static String? getString(String key) {
    return prefs.getString(key);
  }

  static Future<bool> setBool(String key, bool value) async {
    return await prefs.setBool(key, value);
  }

  static bool? getBool(String key) {
    return prefs.getBool(key);
  }

  static Future<bool> setInt(String key, int value) async {
    return await prefs.setInt(key, value);
  }

  static int? getInt(String key) {
    return prefs.getInt(key);
  }

  static Future<bool> remove(String key) async {
    return await prefs.remove(key);
  }

  static Future<bool> clear() async {
    return await prefs.clear();
  }

  static Future<bool> setToken(String token) async {
    return await setString(AppConfig.tokenKey, token);
  }

  static String? getToken() {
    return getString(AppConfig.tokenKey);
  }

  static Future<bool> removeToken() async {
    return await remove(AppConfig.tokenKey);
  }
}
