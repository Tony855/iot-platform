import 'api_client.dart';
import '../models/firmware.dart';

class OtaApi {
  final ApiClient _client;

  OtaApi(this._client);

  Future<List<Firmware>> getUpgradableFirmwares() async {
    final response = await _client.get('/ota/upgradable');
    final list = response.data as List<dynamic>;
    return list.map((e) => Firmware.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Firmware> startUpgrade(String deviceId, String firmwareId) async {
    final response = await _client.post(
      '/ota/upgrade',
      data: {
        'device_id': deviceId,
        'firmware_id': firmwareId,
      },
    );
    return Firmware.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Firmware> getUpgradeProgress(String upgradeId) async {
    final response = await _client.get('/ota/progress/$upgradeId');
    return Firmware.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<Firmware>> getUpgradeHistory({
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _client.get(
      '/ota/history',
      queryParameters: {
        'page': page,
        'page_size': pageSize,
      },
    );
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>;
    return list.map((e) => Firmware.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> cancelUpgrade(String upgradeId) async {
    await _client.delete('/ota/upgrade/$upgradeId');
  }
}
