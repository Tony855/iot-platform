import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/api/alarm_api.dart';
import '../data/models/alarm.dart';
import '../data/repositories/alarm_repository.dart';
import 'auth_provider.dart';

final alarmApiProvider = Provider<AlarmApi>((ref) {
  return AlarmApi(ref.watch(apiClientProvider));
});

final alarmRepositoryProvider = Provider<AlarmRepository>((ref) {
  return AlarmRepository(ref.watch(alarmApiProvider));
});

final alarmListProvider = StateNotifierProvider<AlarmListNotifier, AlarmListState>((ref) {
  return AlarmListNotifier(ref.watch(alarmRepositoryProvider));
});

final unreadAlarmCountProvider = FutureProvider<int>((ref) async {
  return await ref.watch(alarmRepositoryProvider).getUnreadCount();
});

final todayAlarmListProvider = FutureProvider<List<Alarm>>((ref) async {
  return await ref.watch(alarmRepositoryProvider).getTodayAlarms();
});

class AlarmListState {
  final List<Alarm> alarms;
  final bool isLoading;
  final String? error;
  final int page;
  final bool hasMore;

  AlarmListState({
    this.alarms = const [],
    this.isLoading = false,
    this.error,
    this.page = 1,
    this.hasMore = true,
  });

  AlarmListState copyWith({
    List<Alarm>? alarms,
    bool? isLoading,
    String? error,
    int? page,
    bool? hasMore,
  }) {
    return AlarmListState(
      alarms: alarms ?? this.alarms,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class AlarmListNotifier extends StateNotifier<AlarmListState> {
  final AlarmRepository _repository;

  AlarmListNotifier(this._repository) : super(AlarmListState());

  Future<void> loadAlarms({bool refresh = false}) async {
    if (state.isLoading) return;
    try {
      state = state.copyWith(isLoading: true, error: null);
      final page = refresh ? 1 : state.page;
      final alarms = await _repository.getAlarms(page: page);
      state = state.copyWith(
        alarms: refresh ? alarms : [...state.alarms, ...alarms],
        isLoading: false,
        page: page + 1,
        hasMore: alarms.length >= 50,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> markAsRead(String id) async {
    await _repository.markAsRead(id);
    final index = state.alarms.indexWhere((a) => a.id == id);
    if (index >= 0) {
      final newList = [...state.alarms];
      newList[index] = newList[index].copyWith(isRead: true);
      state = state.copyWith(alarms: newList);
    }
  }

  Future<void> markAllAsRead() async {
    await _repository.markAllAsRead();
    final newList = state.alarms.map((a) => a.copyWith(isRead: true)).toList();
    state = state.copyWith(alarms: newList);
  }

  Future<void> deleteAlarm(String id) async {
    await _repository.deleteAlarm(id);
    state = state.copyWith(
      alarms: state.alarms.where((a) => a.id != id).toList(),
    );
  }

  void addAlarm(Alarm alarm) {
    state = state.copyWith(alarms: [alarm, ...state.alarms]);
  }
}
