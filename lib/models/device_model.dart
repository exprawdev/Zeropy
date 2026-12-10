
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
    this.email,
    this.displayName,
    this.deviceModel,
    this.platform,
    this.osVersion,
    this.appVersion,
    this.status = DeviceStatus.unknown,
    this.lastSeen,
    this.connectedAt,
    this.batteryLevel,
    this.batteryUpdatedAt,
    this.latitude,
    this.longitude,
    this.locationAccuracy,
    this.locationUpdatedAt,
  });

  final String id;
  final String deviceName;
  final String? email;
  final String? displayName;
  final String? deviceModel;
  final String? platform;
  final String? osVersion;
  final String? appVersion;
  final DeviceStatus status;
  final DateTime? lastSeen;
  final DateTime? connectedAt;

  final int? batteryLevel;
  final DateTime? batteryUpdatedAt;

  final double? latitude;
  final double? longitude;
  final double? locationAccuracy;
  final DateTime? locationUpdatedAt;

  bool get hasLocation =>
      latitude != null &&
      longitude != null &&
      latitude! >= -90 &&
      latitude! <= 90 &&
      longitude! >= -180 &&
      longitude! <= 180;

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      id: json['id'] as String? ?? '',
      deviceName: json['device_name'] as String? ?? 'Unknown Device',
      email: json['email'] as String?,
      displayName: json['display_name'] as String?,
      deviceModel: json['device_model'] as String?,
      platform: json['platform'] as String?,
      osVersion: json['os_version'] as String?,
      appVersion: json['app_version'] as String?,
      status: _parseStatus(json['status'] as String?),
      lastSeen: _parseDate(json['last_seen']),
      connectedAt: _parseDate(json['connected_at']),
      batteryLevel: _parseInt(json['battery_level']),
      batteryUpdatedAt: _parseUnixDate(json['battery_updated_at']),
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      locationAccuracy: _parseDouble(json['location_accuracy']),
      locationUpdatedAt: _parseUnixDate(json['location_updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device_name': deviceName,
      'email': email,
      'display_name': displayName,
      'device_model': deviceModel,
      'platform': platform,
      'os_version': osVersion,
      'app_version': appVersion,
      'status': status.name,
      'last_seen': lastSeen?.toUtc().toIso8601String(),
      'connected_at': connectedAt?.toUtc().toIso8601String(),
      'battery_level': batteryLevel,
      'battery_updated_at': batteryUpdatedAt == null
          ? null
          : batteryUpdatedAt!.millisecondsSinceEpoch ~/ 1000,
      'latitude': latitude,
      'longitude': longitude,
      'location_accuracy': locationAccuracy,
      'location_updated_at': locationUpdatedAt == null
          ? null
          : locationUpdatedAt!.millisecondsSinceEpoch ~/ 1000,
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

  static DateTime? _parseUnixDate(dynamic value) {
    final timestamp = _parseInt(value);
    if (timestamp == null || timestamp <= 0) return null;

    return DateTime.fromMillisecondsSinceEpoch(
      timestamp * 1000,
      isUtc: true,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
