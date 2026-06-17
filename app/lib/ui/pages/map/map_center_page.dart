import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/device_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/status_badge.dart';

class MapCenterPage extends ConsumerStatefulWidget {
  const MapCenterPage({super.key});

  @override
  ConsumerState<MapCenterPage> createState() => _MapCenterPageState();
}

class _MapCenterPageState extends ConsumerState<MapCenterPage> {
  final MapController _mapController = MapController();
  String? _selectedDeviceId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(deviceListProvider.notifier).loadDevices(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final deviceListState = ref.watch(deviceListProvider);

    final devicesWithLocation = deviceListState.devices
        .where((d) => d.latitude != null && d.longitude != null)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map Center'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context),
          ),
        ],
      ),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: LatLng(
            AppConstants.defaultLatitude,
            AppConstants.defaultLongitude,
          ),
          initialZoom: 10,
          onTap: (_, __) {
            setState(() => _selectedDeviceId = null);
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.iot_platform.app',
          ),
          MarkerLayer(
            markers: devicesWithLocation.map((device) {
              final isSelected = _selectedDeviceId == device.id;
              return Marker(
                point: LatLng(device.latitude!, device.longitude!),
                width: isSelected ? 120 : 40,
                height: isSelected ? 80 : 40,
                child: GestureDetector(
                  onTap: () {
                    setState(() => _selectedDeviceId = device.id);
                  },
                  child: _buildMarker(device, isSelected),
                ),
              );
            }).toList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _mapController.move(
            LatLng(AppConstants.defaultLatitude, AppConstants.defaultLongitude),
            10,
          );
        },
        child: const Icon(Icons.center_focus_strong),
      ),
    );
  }

  Widget _buildMarker(device, bool isSelected) {
    if (isSelected) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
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
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            StatusBadge(status: device.status),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () => context.push('/devices/${device.id}'),
              child: const Text(
                'View Details',
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: device.isOnline ? Colors.green : Colors.grey,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(
        Icons.device_unknown,
        color: Colors.white,
        size: 24,
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filter by Status',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: true,
                    onSelected: (_) => Navigator.pop(context),
                  ),
                  ChoiceChip(
                    label: const Text('Online'),
                    selected: false,
                    onSelected: (_) => Navigator.pop(context),
                  ),
                  ChoiceChip(
                    label: const Text('Offline'),
                    selected: false,
                    onSelected: (_) => Navigator.pop(context),
                  ),
                  ChoiceChip(
                    label: const Text('Alarm'),
                    selected: false,
                    onSelected: (_) => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
