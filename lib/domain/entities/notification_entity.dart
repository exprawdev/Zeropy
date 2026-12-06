
enum NotificationType {
  deviceConnected,
  deviceDisconnected,
  locationUpdated,
  streamingStarted,
  streamingEnded,
  pairingRequest,
  securityAlert,
  system,
  unknown,
}

enum NotificationPriority {
  low,
  normal,
  high,
  urgent,
}

class NotificationEntity {
  const NotificationEntity({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.priority,
    required this.createdAt,
    this.deviceId,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final NotificationPriority priority;
  final DateTime createdAt;
  final String? deviceId;
  final bool isRead;

  bool get isUnread => !isRead;

  bool get isUrgent {
    return priority == NotificationPriority.urgent;
  }

  bool get isHighPriority {
    return priority == NotificationPriority.high ||
        priority == NotificationPriority.urgent;
  }

  bool get belongsToDevice {
    return deviceId != null && deviceId!.trim().isNotEmpty;
  }
}
