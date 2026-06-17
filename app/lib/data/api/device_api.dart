import 'api_client.dart';
import '../models/device.dart';

class DeviceApi {
  final ApiClient _client;

  DeviceApi(this._client);

  Future<List<Device>> getDevices({
    int page = 1,
    int pageSize = 20,
    String? status,
    String? type,
    String? search,
  }) async {
    final response = await _client.get(
      '/devices',
      queryParameters: {
        'page': page,
        'page_size': pageSize,
        if (status != null) 'status': status,
        if (type != null) 'type': type,
        if (search != null) 'search': search,
      },
    );
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>;
    return list.map((e) => Device.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Device> getDevice(String id) async {
    final response = await _client.get('/devices/$id');
    return Device.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Device> createDevice(Map<String, dynamic> data) async {
    final response = await _client.post('/devices', data: data);
    return Device.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Device> updateDevice(String id, Map<String, dynamic> data) async {
    final response = await _client.put('/devices/$id', data: data);
    return Device.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteDevice(String id) async {
    await _client.delete('/devices/$id');
  }

  Future<Map<String, dynamic>> getDeviceTelemetry(
    String id, {
    int duration = 3600,
  }) async {
    final response = await _client.get(
      '/devices/$id/telemetry',
      queryParameters: {'duration': duration},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<void> sendCommand(
    String id,
    String command, {
    Map<String, dynamic>? params,
  }) async {
    await _client.post(
      '/devices/$id/commands',
      data: {
        'command': command,
        if (params != null) 'params': params,
      },
    );
  }

  Future<Map<String, int>> getDeviceStats() async {
    final response = await _client.get('/devices/stats');
    return Map<String, int>.from(response.data as Map<String, dynamic>);
  }
}
