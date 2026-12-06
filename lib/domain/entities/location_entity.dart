
class LocationEntity {
  const LocationEntity({
    required this.deviceId,
    required this.latitude,
    required this.longitude,
    this.accuracy,
    this.altitude,
    this.speed,
    this.heading,
    this.updatedAt,
  });

  final String deviceId;
  final double latitude;
  final double longitude;
  final double? accuracy;
  final double? altitude;
  final double? speed;
  final double? heading;
  final DateTime? updatedAt;

  bool get hasValidCoordinates {
    return latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  bool get hasAccuracyInformation {
    return accuracy != null && accuracy! >= 0;
  }

  bool get hasSpeedInformation {
    return speed != null && speed! >= 0;
  }

  bool get hasHeadingInformation {
    return heading != null &&
        heading! >= 0 &&
        heading! <= 360;
  }
}
