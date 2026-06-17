import '../api/alarm_api.dart';
import '../models/alarm.dart';

class AlarmRepository {
  final AlarmApi _api;

  AlarmRepository(this._api);

  Future<List<Alarm>> getAlarms({
    int page = 1,
    int pageSize = 50,
    String? level,
    String? deviceId,
    bool? isRead,
  }) async {
    return await _api.getAlarms(
      page: page,
      pageSize: pageSize,
      level: level,
      deviceId: deviceId,
      isRead: isRead,
    );
  }

  Future<Alarm> getAlarm(String id) async {
    return await _api.getAlarm(id);
  }

  Future<void> markAsRead(String id) async {
    await _api.markAsRead(id);
  }

  Future<void> markAllAsRead() async {
    await _api.markAllAsRead();
  }

  Future<void> deleteAlarm(String id) async {
    await _api.deleteAlarm(id);
  }

  Future<int> getUnreadCount() async {
    return await _api.getUnreadCount();
  }

  Future<List<Alarm>> getTodayAlarms() async {
    return await _api.getTodayAlarms();
  }
}
