
enum DeviceStatus {
  online,
  offline,
  connecting,
  unknown,
}

class DeviceModel {
  const DeviceModel({
    required this.id,
    required this.deviceName,
    this.deviceModel,
    this.platform,
    this.osVersion,
    this.appVersion,
    this.status = DeviceStatus.unknown,
    this.lastSeen,
    this.connectedAt,
    this.batteryLevel,
  });

  final String id;
  final String deviceName;
  final String? deviceModel;
  final String? platform;
  final String? osVersion;
  final String? appVersion;
  final DeviceStatus status;
  final DateTime? lastSeen;
  final DateTime? connectedAt;
  final int? batteryLevel;

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      id: json['id'] as String? ?? '',
      deviceName: json['device_name'] as String? ?? 'Unknown Device',
      deviceModel: json['device_model'] as String?,
      platform: json['platform'] as String?,
      osVersion: json['os_version'] as String?,
      appVersion: json['app_version'] as String?,
      status: _parseStatus(json['status'] as String?),
      lastSeen: _parseDate(json['last_seen']),
      connectedAt: _parseDate(json['connected_at']),
      batteryLevel: json['battery_level'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device_name': deviceName,
      'device_model': deviceModel,
      'platform': platform,
      'os_version': osVersion,
      'app_version': appVersion,
      'status': status.name,
      'last_seen': lastSeen?.toUtc().toIso8601String(),
      'connected_at': connectedAt?.toUtc().toIso8601String(),
      'battery_level': batteryLevel,
    };
  }

  static DeviceStatus _parseStatus(String? value) {
    return DeviceStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => DeviceStatus.unknown,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
