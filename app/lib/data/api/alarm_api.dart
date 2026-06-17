import 'api_client.dart';
import '../models/alarm.dart';

class AlarmApi {
  final ApiClient _client;

  AlarmApi(this._client);

  Future<List<Alarm>> getAlarms({
    int page = 1,
    int pageSize = 50,
    String? level,
    String? deviceId,
    bool? isRead,
  }) async {
    final response = await _client.get(
      '/alarms',
      queryParameters: {
        'page': page,
        'page_size': pageSize,
        if (level != null) 'level': level,
        if (deviceId != null) 'device_id': deviceId,
        if (isRead != null) 'is_read': isRead,
      },
    );
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>;
    return list.map((e) => Alarm.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Alarm> getAlarm(String id) async {
    final response = await _client.get('/alarms/$id');
    return Alarm.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> markAsRead(String id) async {
    await _client.patch('/alarms/$id', data: {'is_read': true});
  }

  Future<void> markAllAsRead() async {
    await _client.post('/alarms/mark-all-read');
  }

  Future<void> deleteAlarm(String id) async {
    await _client.delete('/alarms/$id');
  }

  Future<int> getUnreadCount() async {
    final response = await _client.get('/alarms/unread-count');
    return response.data['count'] as int;
  }

  Future<List<Alarm>> getTodayAlarms() async {
    final response = await _client.get('/alarms/today');
    final list = response.data as List<dynamic>;
    return list.map((e) => Alarm.fromJson(e as Map<String, dynamic>)).toList();
  }
}
