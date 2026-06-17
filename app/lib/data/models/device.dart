class Device {
  final String id;
  final String name;
  final String type;
  final String status;
  final double? latitude;
  final double? longitude;
  final Map<String, dynamic> telemetry;
  final Map<String, dynamic> settings;
  final DateTime? lastSeen;
  final String? firmwareVersion;

  Device({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    this.latitude,
    this.longitude,
    this.telemetry = const {},
    this.settings = const {},
    this.lastSeen,
    this.firmwareVersion,
  });

  bool get isOnline => status == 'online';

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      status: json['status'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      telemetry: json['telemetry'] as Map<String, dynamic>? ?? {},
      settings: json['settings'] as Map<String, dynamic>? ?? {},
      lastSeen: json['last_seen'] != null
          ? DateTime.parse(json['last_seen'] as String)
          : null,
      firmwareVersion: json['firmware_version'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'telemetry': telemetry,
      'settings': settings,
      'last_seen': lastSeen?.toIso8601String(),
      'firmware_version': firmwareVersion,
    };
  }

  Device copyWith({
    String? id,
    String? name,
    String? type,
    String? status,
    double? latitude,
    double? longitude,
    Map<String, dynamic>? telemetry,
    Map<String, dynamic>? settings,
    DateTime? lastSeen,
    String? firmwareVersion,
  }) {
    return Device(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      telemetry: telemetry ?? this.telemetry,
      settings: settings ?? this.settings,
      lastSeen: lastSeen ?? this.lastSeen,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
    );
  }
}
