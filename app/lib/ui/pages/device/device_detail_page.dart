import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/device_provider.dart';
import '../../../core/utils/format.dart';
import '../../widgets/telemetry_chart.dart';

class DeviceDetailPage extends ConsumerStatefulWidget {
  final String deviceId;

  const DeviceDetailPage({super.key, required this.deviceId});

  @override
  ConsumerState<DeviceDetailPage> createState() => _DeviceDetailPageState();
}

class _DeviceDetailPageState extends ConsumerState<DeviceDetailPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(deviceDetailProvider(widget.deviceId).notifier).loadDevice();
    });
  }

  @override
  Widget build(BuildContext context) {
    final device = ref.watch(deviceDetailProvider(widget.deviceId));

    if (device == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Device Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(device.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () => context.push('/devices/${device.id}/map'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/devices/${device.id}/control'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(deviceDetailProvider(widget.deviceId).notifier).loadDevice();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: device.isOnline
                              ? Colors.green.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getDeviceIcon(device.type),
                          size: 32,
                          color: device.isOnline ? Colors.green : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              device.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: device.isOnline ? Colors.green : Colors.grey,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  device.isOnline ? 'Online' : 'Offline',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Telemetry',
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
                  _TelemetryCard(
                    title: 'Temperature',
                    value: device.telemetry['temperature'] != null
                        ? Format.formatTemperature(
                            (device.telemetry['temperature'] as num).toDouble())
                        : '--',
                    icon: Icons.thermostat,
                    color: Colors.orange,
                  ),
                  _TelemetryCard(
                    title: 'Humidity',
                    value: device.telemetry['humidity'] != null
                        ? Format.formatHumidity(
                            (device.telemetry['humidity'] as num).toDouble())
                        : '--',
                    icon: Icons.water_drop,
                    color: Colors.blue,
                  ),
                  _TelemetryCard(
                    title: 'Voltage',
                    value: device.telemetry['voltage'] != null
                        ? Format.formatVoltage(
                            (device.telemetry['voltage'] as num).toDouble())
                        : '--',
                    icon: Icons.bolt,
                    color: Colors.amber,
                  ),
                  _TelemetryCard(
                    title: 'Current',
                    value: device.telemetry['current'] != null
                        ? Format.formatCurrent(
                            (device.telemetry['current'] as num).toDouble())
                        : '--',
                    icon: Icons.electrical_services,
                    color: Colors.purple,
                  ),
                  _TelemetryCard(
                    title: 'Power',
                    value: device.telemetry['power'] != null
                        ? Format.formatPower(
                            (device.telemetry['power'] as num).toDouble())
                        : '--',
                    icon: Icons.power,
                    color: Colors.green,
                  ),
                  _TelemetryCard(
                    title: 'Signal',
                    value: device.telemetry['rssi'] != null
                        ? '${device.telemetry['rssi']} dBm'
                        : '--',
                    icon: Icons.signal_cellular_alt,
                    color: Colors.teal,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Real-time Chart',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: TelemetryChart(deviceId: device.id),
              ),
              const SizedBox(height: 24),
              Text(
                'Device Info',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _InfoRow(label: 'Device ID', value: device.id),
                      const Divider(),
                      _InfoRow(label: 'Type', value: device.type),
                      const Divider(),
                      _InfoRow(label: 'Firmware', value: device.firmwareVersion ?? 'N/A'),
                      const Divider(),
                      _InfoRow(
                        label: 'Last Seen',
                        value: device.lastSeen != null
                            ? Format.formatDateTime(device.lastSeen!)
                            : 'N/A',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getDeviceIcon(String type) {
    switch (type) {
      case 'sensor':
        return Icons.sensors;
      case 'controller':
        return Icons.settings_remote;
      case 'gateway':
        return Icons.router;
      case 'camera':
        return Icons.videocam;
      case 'actuator':
        return Icons.tune;
      default:
        return Icons.device_unknown;
    }
  }
}

class _TelemetryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _TelemetryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
