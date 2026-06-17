import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/device_provider.dart';
import '../../widgets/device_card.dart';

class DeviceListPage extends ConsumerStatefulWidget {
  const DeviceListPage({super.key});

  @override
  ConsumerState<DeviceListPage> createState() => _DeviceListPageState();
}

class _DeviceListPageState extends ConsumerState<DeviceListPage> {
  final _searchController = TextEditingController();
  String? _selectedStatus;
  String? _selectedType;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(deviceListProvider.notifier).loadDevices(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearch(String query) {
    if (query.isEmpty) {
      ref.read(deviceListProvider.notifier).loadDevices(refresh: true);
    } else {
      ref.read(deviceListProvider.notifier).searchDevices(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deviceListState = ref.watch(deviceListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Devices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search devices...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _handleSearch('');
                        },
                      )
                    : null,
              ),
              onSubmitted: _handleSearch,
            ),
          ),
          if (_selectedStatus != null || _selectedType != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  if (_selectedStatus != null)
                    Chip(
                      label: Text(_selectedStatus!),
                      onDeleted: () {
                        setState(() => _selectedStatus = null);
                      },
                    ),
                  if (_selectedType != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Chip(
                        label: Text(_selectedType!),
                        onDeleted: () {
                          setState(() => _selectedType = null);
                        },
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref.read(deviceListProvider.notifier).loadDevices(refresh: true);
              },
              child: deviceListState.isLoading && deviceListState.devices.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : deviceListState.devices.isEmpty
                      ? const Center(child: Text('No devices found'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: deviceListState.devices.length +
                              (deviceListState.hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == deviceListState.devices.length) {
                              if (deviceListState.isLoading) {
                                return const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Center(child: CircularProgressIndicator()),
                                );
                              }
                              return const SizedBox.shrink();
                            }
                            final device = deviceListState.devices[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: DeviceCard(
                                device: device,
                                onTap: () => context.push('/devices/${device.id}'),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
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
                'Filter Devices',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Text('Status', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _selectedStatus == null,
                    onSelected: (selected) {
                      setState(() => _selectedStatus = null);
                      Navigator.pop(context);
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Online'),
                    selected: _selectedStatus == 'online',
                    onSelected: (selected) {
                      setState(() => _selectedStatus = selected ? 'online' : null);
                      Navigator.pop(context);
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Offline'),
                    selected: _selectedStatus == 'offline',
                    onSelected: (selected) {
                      setState(() => _selectedStatus = selected ? 'offline' : null);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Type', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _selectedType == null,
                    onSelected: (selected) {
                      setState(() => _selectedType = null);
                      Navigator.pop(context);
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Sensor'),
                    selected: _selectedType == 'sensor',
                    onSelected: (selected) {
                      setState(() => _selectedType = selected ? 'sensor' : null);
                      Navigator.pop(context);
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Controller'),
                    selected: _selectedType == 'controller',
                    onSelected: (selected) {
                      setState(() => _selectedType = selected ? 'controller' : null);
                      Navigator.pop(context);
                    },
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
