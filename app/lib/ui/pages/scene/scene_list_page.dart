import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/models/scene.dart';

final sceneListProvider = StateNotifierProvider<SceneListNotifier, List<Scene>>((ref) {
  return SceneListNotifier();
});

class SceneListNotifier extends StateNotifier<List<Scene>> {
  SceneListNotifier() : super([]);

  void addScene(Scene scene) {
    state = [...state, scene];
  }

  void updateScene(Scene scene) {
    final index = state.indexWhere((s) => s.id == scene.id);
    if (index >= 0) {
      final newList = [...state];
      newList[index] = scene;
      state = newList;
    }
  }

  void removeScene(String id) {
    state = state.where((s) => s.id != id).toList();
  }

  void toggleEnabled(String id) {
    final index = state.indexWhere((s) => s.id == id);
    if (index >= 0) {
      final newList = [...state];
      newList[index] = newList[index].copyWith(
        isEnabled: !newList[index].isEnabled,
      );
      state = newList;
    }
  }
}

class SceneListPage extends ConsumerWidget {
  const SceneListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scenes = ref.watch(sceneListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Automation Scenes'),
      ),
      body: scenes.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No scenes yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text('Create your first automation scene'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: scenes.length,
              itemBuilder: (context, index) {
                final scene = scenes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => context.push('/scenes/${scene.id}/edit'),
                    borderRadius: BorderRadius.circular(12),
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
                                  color: scene.isEnabled
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.grey.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.auto_awesome,
                                  color: scene.isEnabled ? Colors.green : Colors.grey,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      scene.name,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    if (scene.description != null)
                                      Text(
                                        scene.description!,
                                        style: Theme.of(context).textTheme.bodySmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: scene.isEnabled,
                                onChanged: (value) {
                                  ref
                                      .read(sceneListProvider.notifier)
                                      .toggleEnabled(scene.id);
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.rule, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                '${scene.conditions.length} condition(s)',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(width: 16),
                              const Icon(Icons.arrow_forward, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                '${scene.actions.length} action(s)',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/scenes/new/edit'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
