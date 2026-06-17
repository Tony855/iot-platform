import '../api/device_api.dart';
import '../models/device.dart';

class DeviceRepository {
  final DeviceApi _api;

  DeviceRepository(this._api);

  Future<List<Device>> getDevices({
    int page = 1,
    int pageSize = 20,
    String? status,
    String? type,
    String? search,
  }) async {
    return await _api.getDevices(
      page: page,
      pageSize: pageSize,
      status: status,
      type: type,
      search: search,
    );
  }

  Future<Device> getDevice(String id) async {
    return await _api.getDevice(id);
  }

  Future<Device> createDevice(Map<String, dynamic> data) async {
    return await _api.createDevice(data);
  }

  Future<Device> updateDevice(String id, Map<String, dynamic> data) async {
    return await _api.updateDevice(id, data);
  }

  Future<void> deleteDevice(String id) async {
    await _api.deleteDevice(id);
  }

  Future<Map<String, dynamic>> getDeviceTelemetry(
    String id, {
    int duration = 3600,
  }) async {
    return await _api.getDeviceTelemetry(id, duration: duration);
  }

  Future<void> sendCommand(
    String id,
    String command, {
    Map<String, dynamic>? params,
  }) async {
    await _api.sendCommand(id, command, params: params);
  }

  Future<Map<String, int>> getDeviceStats() async {
    return await _api.getDeviceStats();
  }
}
