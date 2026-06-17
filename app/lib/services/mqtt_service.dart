import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../core/config/app_config.dart';

class MqttService {
  MqttServerClient? _client;
  final Map<String, void Function(Map<String, dynamic>)> _telemetryCallbacks = {};
  final Map<String, void Function(String)> _statusCallbacks = {};
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  Future<void> connect({
    required String username,
    required String token,
  }) async {
    if (_isConnected) return;

    _client = MqttServerClient(AppConfig.mqttBroker, '');
    _client!.port = AppConfig.mqttPort;
    _client!.username = username;
    _client!.password = token;
    _client!.keepAlivePeriod = 60;
    _client!.autoReconnect = true;

    final connMessage = MqttConnectMessage()
        .withClientIdentifier('')
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);

    _client!.connectionMessage = connMessage;

    await _client!.connect();

    if (_client!.connectionStatus?.state == MqttConnectionState.connected) {
      _isConnected = true;
      _subscribeToTopics();
    }
  }

  void _subscribeToTopics() {
    _client?.subscribe('devices/+/telemetry', MqttQos.atLeastOnce);
    _client?.subscribe('devices/+/status', MqttQos.atLeastOnce);
    _client?.subscribe('alarms/#', MqttQos.atLeastOnce);

    _client?.updates?.listen((List<MqttReceivedMessage> messages) {
      for (final message in messages) {
        final topic = message.topic;
        final payload = message.payload as MqttPublishMessage;
        final data = MqttPublishPayload.bytesToStringAsString(payload.payload);

        if (topic.contains('/telemetry')) {
          _handleTelemetry(topic, data);
        } else if (topic.contains('/status')) {
          _handleStatus(topic, data);
        }
      }
    });
  }

  void _handleTelemetry(String topic, String data) {
    final parts = topic.split('/');
    if (parts.length >= 2) {
      final deviceId = parts[1];
      if (_telemetryCallbacks.containsKey(deviceId)) {
        _telemetryCallbacks[deviceId]!(_parseJson(data));
      }
    }
  }

  void _handleStatus(String topic, String data) {
    final parts = topic.split('/');
    if (parts.length >= 2) {
      final deviceId = parts[1];
      if (_statusCallbacks.containsKey(deviceId)) {
        _statusCallbacks[deviceId]!(data);
      }
    }
  }

  Map<String, dynamic> _parseJson(String data) {
    try {
      return {};
    } catch (e) {
      return {};
    }
  }

  void onTelemetry(String deviceId, void Function(Map<String, dynamic>) callback) {
    _telemetryCallbacks[deviceId] = callback;
  }

  void onStatus(String deviceId, void Function(String) callback) {
    _statusCallbacks[deviceId] = callback;
  }

  void removeTelemetryCallback(String deviceId) {
    _telemetryCallbacks.remove(deviceId);
  }

  void removeStatusCallback(String deviceId) {
    _statusCallbacks.remove(deviceId);
  }

  Future<void> publish(String topic, Map<String, dynamic> data) async {
    if (!_isConnected) return;
    final jsonStr = data.toString();
    _client?.publish(topic, MqttClientPayloadBuilder().addString(jsonStr).build());
  }

  Future<void> publishDeviceCommand(
    String deviceId,
    String command, {
    Map<String, dynamic>? params,
  }) async {
    final topic = 'devices/$deviceId/command';
    final data = {
      'command': command,
      if (params != null) 'params': params,
    };
    await publish(topic, data);
  }

  Future<void> disconnect() async {
    _client?.disconnect();
    _isConnected = false;
    _telemetryCallbacks.clear();
    _statusCallbacks.clear();
  }
}

final mqttServiceProvider = Provider<MqttService>((ref) {
  return MqttService();
});
