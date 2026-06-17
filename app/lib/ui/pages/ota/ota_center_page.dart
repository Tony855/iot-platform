import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/firmware.dart';

final otaListProvider = FutureProvider<List<Firmware>>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  return [];
});

final upgradeHistoryProvider = FutureProvider<List<Firmware>>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  return [];
});

class OtaCenterPage extends ConsumerStatefulWidget {
  const OtaCenterPage({super.key});

  @override
  ConsumerState<OtaCenterPage> createState() => _OtaCenterPageState();
}

class _OtaCenterPageState extends ConsumerState<OtaCenterPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OTA Center'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Upgradable'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _UpgradableTab(),
          _HistoryTab(),
        ],
      ),
    );
  }
}

class _UpgradableTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upgradables = ref.watch(otaListProvider);

    return upgradables.when(
      data: (firmwares) {
        if (firmwares.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 64, color: Colors.green),
                SizedBox(height: 16),
                Text('All devices are up to date'),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: firmwares.length,
          itemBuilder: (context, index) {
            final firmware = firmwares[index];
            return _FirmwareCard(firmware: firmware);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _HistoryTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(upgradeHistoryProvider);

    return history.when(
      data: (firmwares) {
        if (firmwares.isEmpty) {
          return const Center(
            child: Text('No upgrade history'),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: firmwares.length,
          itemBuilder: (context, index) {
            final firmware = firmwares[index];
            return _FirmwareCard(firmware: firmware, isHistory: true);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _FirmwareCard extends StatelessWidget {
  final Firmware firmware;
  final bool isHistory;

  const _FirmwareCard({
    required this.firmware,
    this.isHistory = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.system_update,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        firmware.version,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Size: ${_formatBytes(firmware.size)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (!isHistory)
                  FilledButton(
                    onPressed: () {
                      _showUpgradeDialog(context, firmware);
                    },
                    child: const Text('Upgrade'),
                  ),
              ],
            ),
            if (firmware.changelog != null) ...[
              const SizedBox(height: 12),
              Text(
                firmware.changelog!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (firmware.isUpgrading) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(value: firmware.progress / 100),
              const SizedBox(height: 4),
              Text(
                '${firmware.progress.toInt()}%',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showUpgradeDialog(BuildContext context, Firmware firmware) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Upgrade'),
          content: Text(
            'Upgrade ${firmware.version} to this device?\n\n'
            'The device may restart during the upgrade process.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Upgrade started')),
                );
              },
              child: const Text('Upgrade'),
            ),
          ],
        );
      },
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
  }
}
