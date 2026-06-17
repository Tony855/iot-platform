import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/device_provider.dart';
import '../../../providers/alarm_provider.dart';
import '../../../data/models/alarm.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/alarm_item.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(deviceListProvider.notifier).loadDevices(refresh: true);
      ref.read(authStateProvider.notifier).checkAuthStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final deviceListState = ref.watch(deviceListProvider);
    final todayAlarms = ref.watch(todayAlarmListProvider);

    final onlineCount = deviceListState.devices.where((d) => d.isOnline).length;
    final offlineCount = deviceListState.devices.length - onlineCount;

    return Scaffold(
      appBar: AppBar(
        title: Text('IoT Platform'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/messages'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(deviceListProvider.notifier).loadDevices(refresh: true);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, ${authState.user?.username ?? 'User'}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Here is your device overview',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Online',
                      value: onlineCount.toString(),
                      icon: Icons.check_circle,
                      color: Colors.green,
                      onTap: () => context.push('/devices'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Offline',
                      value: offlineCount.toString(),
                      icon: Icons.cancel,
                      color: Colors.grey,
                      onTap: () => context.push('/devices'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _QuickActionCard(
                    icon: Icons.devices,
                    title: 'Devices',
                    onTap: () => context.push('/devices'),
                  ),
                  _QuickActionCard(
                    icon: Icons.map,
                    title: 'Map',
                    onTap: () => context.push('/map'),
                  ),
                  _QuickActionCard(
                    icon: Icons.warning_amber,
                    title: 'Alarms',
                    onTap: () => context.push('/messages'),
                  ),
                  _QuickActionCard(
                    icon: Icons.system_update,
                    title: 'OTA',
                    onTap: () => context.push('/ota'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Today\'s Alarms',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton(
                    onPressed: () => context.push('/messages'),
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              todayAlarms.when(
                data: (alarms) {
                  if (alarms.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: Text('No alarms today'),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: alarms.take(5).map((alarm) {
                      return AlarmItem(alarm: alarm);
                    }).toList(),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(title, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
