import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../core/config/app_config.dart';

final mqttServiceProvider = StateNotifierProvider<MqttServiceNotifier, MqttState>((ref) {
  return MqttServiceNotifier();
});

class MqttState {
  final bool isConnected;
  final bool isConnecting;
  final String? error;
  final Map<String, Map<String, dynamic>> deviceTelemetry;
  final Map<String, String> deviceStatus;

  MqttState({
    this.isConnected = false,
    this.isConnecting = false,
    this.error,
    this.deviceTelemetry = const {},
    this.deviceStatus = const {},
  });

  MqttState copyWith({
    bool? isConnected,
    bool? isConnecting,
    String? error,
    Map<String, Map<String, dynamic>>? deviceTelemetry,
    Map<String, String>? deviceStatus,
  }) {
    return MqttState(
      isConnected: isConnected ?? this.isConnected,
      isConnecting: isConnecting ?? this.isConnecting,
      error: error,
      deviceTelemetry: deviceTelemetry ?? this.deviceTelemetry,
      deviceStatus: deviceStatus ?? this.deviceStatus,
    );
  }
}

class MqttServiceNotifier extends StateNotifier<MqttState> {
  MqttServerClient? _client;

  MqttServiceNotifier() : super(MqttState());

  Future<void> connect({
    required String username,
    required String token,
  }) async {
    if (state.isConnecting || state.isConnected) return;

    try {
      state = state.copyWith(isConnecting: true, error: null);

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
        state = state.copyWith(isConnected: true, isConnecting: false);
        _subscribeToTopics();
      } else {
        state = state.copyWith(
          isConnecting: false,
          error: 'Failed to connect to MQTT broker',
        );
      }
    } catch (e) {
      state = state.copyWith(isConnecting: false, error: e.toString());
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
    // Format: devices/{deviceId}/telemetry
    final parts = topic.split('/');
    if (parts.length >= 2) {
      final deviceId = parts[1];
      final telemetry = Map<String, dynamic>.from(
        (data.isNotEmpty) ? _parseJson(data) : {},
      );
      final newDeviceTelemetry = Map<String, Map<String, dynamic>>.from(state.deviceTelemetry);
      newDeviceTelemetry[deviceId] = telemetry;
      state = state.copyWith(deviceTelemetry: newDeviceTelemetry);
    }
  }

  void _handleStatus(String topic, String data) {
    // Format: devices/{deviceId}/status
    final parts = topic.split('/');
    if (parts.length >= 2) {
      final deviceId = parts[1];
      final newDeviceStatus = Map<String, String>.from(state.deviceStatus);
      newDeviceStatus[deviceId] = data;
      state = state.copyWith(deviceStatus: newDeviceStatus);
    }
  }

  Map<String, dynamic> _parseJson(String data) {
    try {
      return Map<String, dynamic>.from(
        (data.isNotEmpty) ? {} : {},
      );
    } catch (e) {
      return {};
    }
  }

  Future<void> publish(String topic, String data) async {
    if (!state.isConnected) return;
    _client?.publish(topic, MqttClientPayloadBuilder().addString(data).build());
  }

  Future<void> subscribe(String topic) async {
    if (!state.isConnected) return;
    _client?.subscribe(topic, MqttQos.atLeastOnce);
  }

  Future<void> unsubscribe(String topic) async {
    if (!state.isConnected) return;
    _client?.unsubscribe(topic);
  }

  Future<void> disconnect() async {
    _client?.disconnect();
    state = MqttState();
  }
}
