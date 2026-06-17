import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/api/device_api.dart';
import '../data/models/device.dart';
import '../data/repositories/device_repository.dart';
import 'auth_provider.dart';

final deviceApiProvider = Provider<DeviceApi>((ref) {
  return DeviceApi(ref.watch(apiClientProvider));
});

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  return DeviceRepository(ref.watch(deviceApiProvider));
});

final deviceListProvider = StateNotifierProvider<DeviceListNotifier, DeviceListState>((ref) {
  return DeviceListNotifier(ref.watch(deviceRepositoryProvider));
});

final deviceDetailProvider = StateNotifierProvider.family<DeviceDetailNotifier, Device?, String>((ref, deviceId) {
  return DeviceDetailNotifier(ref.watch(deviceRepositoryProvider), deviceId);
});

final deviceStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  return await ref.watch(deviceRepositoryProvider).getDeviceStats();
});

class DeviceListState {
  final List<Device> devices;
  final bool isLoading;
  final String? error;
  final int page;
  final bool hasMore;

  DeviceListState({
    this.devices = const [],
    this.isLoading = false,
    this.error,
    this.page = 1,
    this.hasMore = true,
  });

  DeviceListState copyWith({
    List<Device>? devices,
    bool? isLoading,
    String? error,
    int? page,
    bool? hasMore,
  }) {
    return DeviceListState(
      devices: devices ?? this.devices,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class DeviceListNotifier extends StateNotifier<DeviceListState> {
  final DeviceRepository _repository;

  DeviceListNotifier(this._repository) : super(DeviceListState());

  Future<void> loadDevices({bool refresh = false}) async {
    if (state.isLoading) return;
    try {
      state = state.copyWith(isLoading: true, error: null);
      final page = refresh ? 1 : state.page;
      final devices = await _repository.getDevices(page: page);
      state = state.copyWith(
        devices: refresh ? devices : [...state.devices, ...devices],
        isLoading: false,
        page: page + 1,
        hasMore: devices.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> searchDevices(String query) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final devices = await _repository.getDevices(search: query);
      state = state.copyWith(
        devices: devices,
        isLoading: false,
        hasMore: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void updateDevice(Device device) {
    final index = state.devices.indexWhere((d) => d.id == device.id);
    if (index >= 0) {
      final newList = [...state.devices];
      newList[index] = device;
      state = state.copyWith(devices: newList);
    }
  }
}

class DeviceDetailNotifier extends StateNotifier<Device?> {
  final DeviceRepository _repository;
  final String _deviceId;

  DeviceDetailNotifier(this._repository, this._deviceId) : super(null);

  Future<void> loadDevice() async {
    try {
      state = await _repository.getDevice(_deviceId);
    } catch (e) {
      // Handle error
    }
  }

  Future<void> sendCommand(String command, {Map<String, dynamic>? params}) async {
    await _repository.sendCommand(_deviceId, command, params: params);
  }

  void updateTelemetry(Map<String, dynamic> telemetry) {
    if (state != null) {
      state = state!.copyWith(telemetry: telemetry);
    }
  }
}
