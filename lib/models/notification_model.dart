
enum NotificationType {
  deviceConnected,
  deviceDisconnected,
  locationUpdated,
  pairingRequest,
  pairingApproved,
  pairingRejected,
  streamingStarted,
  streamingStopped,
  system,
  unknown,
}

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    this.deviceId,
    this.type = NotificationType.unknown,
    this.isRead = false,
    this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final String? deviceId;
  final NotificationType type;
  final bool isRead;
  final DateTime? createdAt;

  factory NotificationModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return NotificationModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      deviceId: json['device_id'] as String?,
      type: _parseType(json['type'] as String?),
      isRead: json['is_read'] == true ||
          json['is_read'] == 1,
      createdAt: _parseDate(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'device_id': deviceId,
      'type': type.name,
      'is_read': isRead,
      'created_at': createdAt?.toUtc().toIso8601String(),
    };
  }

  NotificationModel copyWith({
    String? title,
    String? message,
    String? deviceId,
    NotificationType? type,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id,
      title: title ?? this.title,
      message: message ?? this.message,
      deviceId: deviceId ?? this.deviceId,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static NotificationType _parseType(String? value) {
    return NotificationType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => NotificationType.unknown,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
