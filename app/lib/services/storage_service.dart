import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config/app_config.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('StorageService not initialized');
    }
    return _prefs!;
  }

  // Token
  static Future<bool> setToken(String token) async {
    return await prefs.setString(AppConfig.tokenKey, token);
  }

  static String? getToken() {
    return prefs.getString(AppConfig.tokenKey);
  }

  static Future<bool> removeToken() async {
    return await prefs.remove(AppConfig.tokenKey);
  }

  // User
  static Future<bool> setUser(Map<String, dynamic> user) async {
    return await prefs.setString(AppConfig.userKey, jsonEncode(user));
  }

  static Map<String, dynamic>? getUser() {
    final data = prefs.getString(AppConfig.userKey);
    if (data != null) {
      return jsonDecode(data) as Map<String, dynamic>;
    }
    return null;
  }

  static Future<bool> removeUser() async {
    return await prefs.remove(AppConfig.userKey);
  }

  // Device Cache
  static Future<bool> setDeviceCache(List<Map<String, dynamic>> devices) async {
    return await prefs.setString(AppConfig.deviceCacheKey, jsonEncode(devices));
  }

  static List<Map<String, dynamic>> getDeviceCache() {
    final data = prefs.getString(AppConfig.deviceCacheKey);
    if (data != null) {
      final list = jsonDecode(data) as List<dynamic>;
      return list.map((e) => e as Map<String, dynamic>).toList();
    }
    return [];
  }

  static Future<bool> clearDeviceCache() async {
    return await prefs.remove(AppConfig.deviceCacheKey);
  }

  // Settings
  static Future<bool> setSettings(Map<String, dynamic> settings) async {
    return await prefs.setString(AppConfig.settingsKey, jsonEncode(settings));
  }

  static Map<String, dynamic> getSettings() {
    final data = prefs.getString(AppConfig.settingsKey);
    if (data != null) {
      return jsonDecode(data) as Map<String, dynamic>;
    }
    return {};
  }

  // Generic methods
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
}
