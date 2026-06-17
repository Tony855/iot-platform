class AppConfig {
  static const String appName = 'IoT Platform';
  static const String baseUrl = 'https://api.iot-platform.com';
  static const String mqttBroker = 'mqtt.iot-platform.com';
  static const int mqttPort = 1883;
  static const String mqttUsername = '';
  static const String mqttPassword = '';

  static const Duration httpTimeout = Duration(seconds: 30);
  static const Duration splashDuration = Duration(seconds: 2);

  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String deviceCacheKey = 'device_cache';
  static const String settingsKey = 'app_settings';
}
