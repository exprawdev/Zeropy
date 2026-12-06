
enum DeviceConnectionStatus {
  online,
  offline,
  connecting,
  unknown,
}

class DeviceEntity {
  const DeviceEntity({
    required this.id,
    required this.deviceName,
    this.deviceModel,
    this.platform,
    this.osVersion,
    this.appVersion,
    this.status = DeviceConnectionStatus.unknown,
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
  final DeviceConnectionStatus status;
  final DateTime? lastSeen;
  final DateTime? connectedAt;
  final int? batteryLevel;

  bool get isOnline {
    return status == DeviceConnectionStatus.online;
  }

  bool get isOffline {
    return status == DeviceConnectionStatus.offline;
  }

  bool get hasBatteryInformation {
    return batteryLevel != null &&
        batteryLevel! >= 0 &&
        batteryLevel! <= 100;
  }

  DeviceEntity copyWith({
    String? deviceName,
    String? deviceModel,
    String? platform,
    String? osVersion,
    String? appVersion,
    DeviceConnectionStatus? status,
    DateTime? lastSeen,
    DateTime? connectedAt,
    int? batteryLevel,
  }) {
    return DeviceEntity(
      id: id,
      deviceName: deviceName ?? this.deviceName,
      deviceModel: deviceModel ?? this.deviceModel,
      platform: platform ?? this.platform,
      osVersion: osVersion ?? this.osVersion,
      appVersion: appVersion ?? this.appVersion,
      status: status ?? this.status,
      lastSeen: lastSeen ?? this.lastSeen,
      connectedAt: connectedAt ?? this.connectedAt,
      batteryLevel: batteryLevel ?? this.batteryLevel,
    );
  }
}
