import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../providers/device_provider.dart';
import '../../widgets/status_badge.dart';

class DeviceMapPage extends ConsumerWidget {
  final String deviceId;

  const DeviceMapPage({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = ref.watch(deviceDetailProvider(deviceId));

    if (device == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Device Location')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final lat = device.latitude ?? 39.9042;
    final lng = device.longitude ?? 116.4074;
    final center = LatLng(lat, lng);

    return Scaffold(
      appBar: AppBar(
        title: Text(device.name),
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: center,
          initialZoom: 15,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.iot_platform.app',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: center,
                width: 100,
                height: 60,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            device.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          StatusBadge(status: device.status),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 30,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ref.read(deviceDetailProvider(deviceId).notifier).loadDevice();
        },
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
