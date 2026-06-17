class Scene {
  final String id;
  final String name;
  final String? description;
  final bool isEnabled;
  final List<SceneCondition> conditions;
  final List<SceneAction> actions;
  final DateTime createdAt;
  final DateTime? lastTriggered;

  Scene({
    required this.id,
    required this.name,
    this.description,
    this.isEnabled = true,
    this.conditions = const [],
    this.actions = const [],
    required this.createdAt,
    this.lastTriggered,
  });

  factory Scene.fromJson(Map<String, dynamic> json) {
    return Scene(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      isEnabled: json['is_enabled'] as bool? ?? true,
      conditions: (json['conditions'] as List<dynamic>?)
              ?.map((e) => SceneCondition.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      actions: (json['actions'] as List<dynamic>?)
              ?.map((e) => SceneAction.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
      lastTriggered: json['last_triggered'] != null
          ? DateTime.parse(json['last_triggered'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'is_enabled': isEnabled,
      'conditions': conditions.map((e) => e.toJson()).toList(),
      'actions': actions.map((e) => e.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'last_triggered': lastTriggered?.toIso8601String(),
    };
  }

  Scene copyWith({
    String? id,
    String? name,
    String? description,
    bool? isEnabled,
    List<SceneCondition>? conditions,
    List<SceneAction>? actions,
    DateTime? createdAt,
    DateTime? lastTriggered,
  }) {
    return Scene(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isEnabled: isEnabled ?? this.isEnabled,
      conditions: conditions ?? this.conditions,
      actions: actions ?? this.actions,
      createdAt: createdAt ?? this.createdAt,
      lastTriggered: lastTriggered ?? this.lastTriggered,
    );
  }
}

class SceneCondition {
  final String deviceId;
  final String property;
  final String operator;
  final dynamic value;

  SceneCondition({
    required this.deviceId,
    required this.property,
    required this.operator,
    required this.value,
  });

  factory SceneCondition.fromJson(Map<String, dynamic> json) {
    return SceneCondition(
      deviceId: json['device_id'] as String,
      property: json['property'] as String,
      operator: json['operator'] as String,
      value: json['value'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'property': property,
      'operator': operator,
      'value': value,
    };
  }
}

class SceneAction {
  final String deviceId;
  final String command;
  final Map<String, dynamic> params;

  SceneAction({
    required this.deviceId,
    required this.command,
    this.params = const {},
  });

  factory SceneAction.fromJson(Map<String, dynamic> json) {
    return SceneAction(
      deviceId: json['device_id'] as String,
      command: json['command'] as String,
      params: json['params'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'command': command,
      'params': params,
    };
  }
}
