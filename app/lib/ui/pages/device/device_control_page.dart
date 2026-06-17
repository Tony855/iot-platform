import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/device_provider.dart';

class DeviceControlPage extends ConsumerStatefulWidget {
  final String deviceId;

  const DeviceControlPage({super.key, required this.deviceId});

  @override
  ConsumerState<DeviceControlPage> createState() => _DeviceControlPageState();
}

class _DeviceControlPageState extends ConsumerState<DeviceControlPage> {
  final Map<String, dynamic> _settings = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final device = ref.read(deviceDetailProvider(widget.deviceId));
      if (device != null) {
        setState(() {
          _settings.addAll(device.settings);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final device = ref.watch(deviceDetailProvider(widget.deviceId));

    if (device == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Device Control')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Control: ${device.name}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Relay Control',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Relay 1'),
                    subtitle: const Text('Main power switch'),
                    value: _settings['relay1'] == true,
                    onChanged: (value) {
                      setState(() => _settings['relay1'] = value);
                      ref
                          .read(deviceDetailProvider(widget.deviceId).notifier)
                          .sendCommand('relay1', params: {'value': value});
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Relay 2'),
                    subtitle: const Text('Auxiliary switch'),
                    value: _settings['relay2'] == true,
                    onChanged: (value) {
                      setState(() => _settings['relay2'] = value);
                      ref
                          .read(deviceDetailProvider(widget.deviceId).notifier)
                          .sendCommand('relay2', params: {'value': value});
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'PWM Dimming',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Brightness'),
                        Text('${(_settings['pwm_duty'] ?? 0)}%'),
                      ],
                    ),
                    Slider(
                      value: (_settings['pwm_duty'] ?? 0).toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 100,
                      onChanged: (value) {
                        setState(() => _settings['pwm_duty'] = value.toInt());
                      },
                      onChangeEnd: (value) {
                        ref
                            .read(deviceDetailProvider(widget.deviceId).notifier)
                            .sendCommand('pwm_duty', params: {'value': value.toInt()});
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Motor Control',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            ref
                                .read(deviceDetailProvider(widget.deviceId).notifier)
                                .sendCommand('motor', params: {'direction': 'forward'});
                          },
                          icon: const Icon(Icons.arrow_upward),
                          label: const Text('Forward'),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            ref
                                .read(deviceDetailProvider(widget.deviceId).notifier)
                                .sendCommand('motor', params: {'direction': 'stop'});
                          },
                          icon: const Icon(Icons.stop),
                          label: const Text('Stop'),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            ref
                                .read(deviceDetailProvider(widget.deviceId).notifier)
                                .sendCommand('motor', params: {'direction': 'reverse'});
                          },
                          icon: const Icon(Icons.arrow_downward),
                          label: const Text('Reverse'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Speed'),
                        Text('${(_settings['motor_speed'] ?? 0)}%'),
                      ],
                    ),
                    Slider(
                      value: (_settings['motor_speed'] ?? 0).toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 100,
                      onChanged: (value) {
                        setState(() => _settings['motor_speed'] = value.toInt());
                      },
                      onChangeEnd: (value) {
                        ref
                            .read(deviceDetailProvider(widget.deviceId).notifier)
                            .sendCommand('motor_speed', params: {'value': value.toInt()});
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Valve Control',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Valve Position'),
                        Text('${(_settings['valve_position'] ?? 0)}%'),
                      ],
                    ),
                    Slider(
                      value: (_settings['valve_position'] ?? 0).toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 100,
                      onChanged: (value) {
                        setState(() => _settings['valve_position'] = value.toInt());
                      },
                      onChangeEnd: (value) {
                        ref
                            .read(deviceDetailProvider(widget.deviceId).notifier)
                            .sendCommand('valve', params: {'position': value.toInt()});
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
