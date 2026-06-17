class AppConstants {
  static const String appName = 'IoT Platform';
  static const int maxDevicesPerPage = 20;
  static const int maxAlarmsPerPage = 50;
  static const int chartDataPoints = 60;

  static const double defaultLatitude = 39.9042;
  static const double defaultLongitude = 116.4074;

  static const List<String> deviceTypes = [
    'sensor',
    'controller',
    'gateway',
    'camera',
    'actuator',
  ];

  static const List<String> alarmLevels = [
    'info',
    'warning',
    'error',
    'critical',
  ];

  static const Map<String, String> alarmLevelColors = {
    'info': '#2196F3',
    'warning': '#FF9800',
    'error': '#F44336',
    'critical': '#9C27B0',
  };
}
