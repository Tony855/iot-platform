import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/models/scene.dart';
import '../../../providers/device_provider.dart';

class SceneEditPage extends ConsumerStatefulWidget {
  final String? sceneId;

  const SceneEditPage({super.key, this.sceneId});

  @override
  ConsumerState<SceneEditPage> createState() => _SceneEditPageState();
}

class _SceneEditPageState extends ConsumerState<SceneEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  List<SceneCondition> _conditions = [];
  List<SceneAction> _actions = [];

  bool get isEditing => widget.sceneId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final scenes = ref.read(sceneListProvider);
      final scene = scenes.firstWhere(
        (s) => s.id == widget.sceneId,
        orElse: () => throw Exception('Scene not found'),
      );
      _nameController.text = scene.name;
      _descriptionController.text = scene.description ?? '';
      _conditions = List.from(scene.conditions);
      _actions = List.from(scene.actions);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Scene' : 'New Scene'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _deleteScene(context),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Scene Name',
                prefixIcon: Icon(Icons.auto_awesome),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'IF Conditions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton.icon(
                  onPressed: _addCondition,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            if (_conditions.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No conditions added',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ),
              )
            else
              ..._conditions.asMap().entries.map((entry) {
                final index = entry.key;
                final condition = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.rule),
                    title: Text('Device: ${condition.deviceId}'),
                    subtitle: Text(
                      '${condition.property} ${condition.operator} ${condition.value}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() => _conditions.removeAt(index));
                      },
                    ),
                  ),
                );
              }),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'THEN Actions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton.icon(
                  onPressed: _addAction,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            if (_actions.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No actions added',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ),
              )
            else
              ..._actions.asMap().entries.map((entry) {
                final index = entry.key;
                final action = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.bolt),
                    title: Text('Device: ${action.deviceId}'),
                    subtitle: Text('Command: ${action.command}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() => _actions.removeAt(index));
                      },
                    ),
                  ),
                );
              }),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saveScene,
              child: Text(isEditing ? 'Update Scene' : 'Create Scene'),
            ),
          ],
        ),
      ),
    );
  }

  void _addCondition() {
    _showConditionDialog();
  }

  void _addAction() {
    _showActionDialog();
  }

  void _showConditionDialog() {
    final deviceController = TextEditingController();
    final propertyController = TextEditingController();
    final valueController = TextEditingController();
    String operator = '>';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Condition'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: deviceController,
                  decoration: const InputDecoration(labelText: 'Device ID'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: propertyController,
                  decoration: const InputDecoration(labelText: 'Property'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: operator,
                  decoration: const InputDecoration(labelText: 'Operator'),
                  items: const [
                    DropdownMenuItem(value: '>', child: Text('>')),
                    DropdownMenuItem(value: '<', child: Text('<')),
                    DropdownMenuItem(value: '>=', child: Text('>=')),
                    DropdownMenuItem(value: '<=', child: Text('<=')),
                    DropdownMenuItem(value: '==', child: Text('==')),
                  ],
                  onChanged: (value) {
                    operator = value!;
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: valueController,
                  decoration: const InputDecoration(labelText: 'Value'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  _conditions.add(SceneCondition(
                    deviceId: deviceController.text,
                    property: propertyController.text,
                    operator: operator,
                    value: valueController.text,
                  ));
                });
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showActionDialog() {
    final deviceController = TextEditingController();
    final commandController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Action'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: deviceController,
                  decoration: const InputDecoration(labelText: 'Device ID'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: commandController,
                  decoration: const InputDecoration(labelText: 'Command'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  _actions.add(SceneAction(
                    deviceId: deviceController.text,
                    command: commandController.text,
                  ));
                });
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _saveScene() {
    if (!_formKey.currentState!.validate()) return;

    final scene = Scene(
      id: widget.sceneId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      description: _descriptionController.text.isEmpty
          ? null
          : _descriptionController.text,
      conditions: _conditions,
      actions: _actions,
      createdAt: DateTime.now(),
    );

    if (isEditing) {
      ref.read(sceneListProvider.notifier).updateScene(scene);
    } else {
      ref.read(sceneListProvider.notifier).addScene(scene);
    }

    context.pop();
  }

  void _deleteScene(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Scene'),
          content: const Text('Are you sure you want to delete this scene?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                ref.read(sceneListProvider.notifier).removeScene(widget.sceneId!);
                Navigator.pop(context);
                context.pop();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
