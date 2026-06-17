class Firmware {
  final String id;
  final String deviceId;
  final String version;
  final String status;
  final int size;
  final String downloadUrl;
  final String? changelog;
  final double progress;
  final DateTime? startedAt;
  final DateTime? completedAt;

  Firmware({
    required this.id,
    required this.deviceId,
    required this.version,
    required this.status,
    required this.size,
    required this.downloadUrl,
    this.changelog,
    this.progress = 0,
    this.startedAt,
    this.completedAt,
  });

  bool get isUpgrading => status == 'upgrading';
  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';

  factory Firmware.fromJson(Map<String, dynamic> json) {
    return Firmware(
      id: json['id'] as String,
      deviceId: json['device_id'] as String,
      version: json['version'] as String,
      status: json['status'] as String,
      size: json['size'] as int,
      downloadUrl: json['download_url'] as String,
      changelog: json['changelog'] as String?,
      progress: (json['progress'] as num?)?.toDouble() ?? 0,
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'] as String)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device_id': deviceId,
      'version': version,
      'status': status,
      'size': size,
      'download_url': downloadUrl,
      'changelog': changelog,
      'progress': progress,
      'started_at': startedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  Firmware copyWith({
    String? id,
    String? deviceId,
    String? version,
    String? status,
    int? size,
    String? downloadUrl,
    String? changelog,
    double? progress,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return Firmware(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      version: version ?? this.version,
      status: status ?? this.status,
      size: size ?? this.size,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      changelog: changelog ?? this.changelog,
      progress: progress ?? this.progress,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
