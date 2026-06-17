import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/alarm_provider.dart';
import '../../widgets/alarm_item.dart';

class MessageCenterPage extends ConsumerStatefulWidget {
  const MessageCenterPage({super.key});

  @override
  ConsumerState<MessageCenterPage> createState() => _MessageCenterPageState();
}

class _MessageCenterPageState extends ConsumerState<MessageCenterPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      ref.read(alarmListProvider.notifier).loadAlarms(refresh: true);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alarmListState = ref.watch(alarmListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Message Center'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () {
              ref.read(alarmListProvider.notifier).markAllAsRead();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Alarms'),
            Tab(text: 'System'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          RefreshIndicator(
            onRefresh: () async {
              await ref.read(alarmListProvider.notifier).loadAlarms(refresh: true);
            },
            child: alarmListState.isLoading && alarmListState.alarms.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : alarmListState.alarms.isEmpty
                    ? const Center(child: Text('No alarms'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: alarmListState.alarms.length,
                        itemBuilder: (context, index) {
                          final alarm = alarmListState.alarms[index];
                          return AlarmItem(
                            alarm: alarm,
                            onTap: () {
                              ref
                                  .read(alarmListProvider.notifier)
                                  .markAsRead(alarm.id);
                              _showAlarmDetail(alarm);
                            },
                          );
                        },
                      ),
          ),
          const Center(
            child: Text('No system notifications'),
          ),
        ],
      ),
    );
  }

  void _showAlarmDetail(alarm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _getLevelColor(alarm.level).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getLevelIcon(alarm.level),
                          color: _getLevelColor(alarm.level),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alarm.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              alarm.deviceName,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Message',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(alarm.message),
                  const SizedBox(height: 24),
                  Text(
                    'Time',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(alarm.createdAt.toString()),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'critical':
        return Colors.purple;
      case 'error':
        return Colors.red;
      case 'warning':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  IconData _getLevelIcon(String level) {
    switch (level) {
      case 'critical':
        return Icons.error;
      case 'error':
        return Icons.warning;
      case 'warning':
        return Icons.info;
      default:
        return Icons.notifications;
    }
  }
}
