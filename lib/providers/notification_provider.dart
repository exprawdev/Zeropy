
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/notification_model.dart';

class NotificationState {
  const NotificationState({
    this.notifications = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<NotificationModel> notifications;
  final bool isLoading;
  final String? errorMessage;

  int get unreadCount {
    return notifications.where((item) => !item.isRead).length;
  }

  NotificationState copyWith({
    List<NotificationModel>? notifications,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}

final notificationProvider =
    NotifierProvider<NotificationNotifier, NotificationState>(
  NotificationNotifier.new,
);

class NotificationNotifier extends Notifier<NotificationState> {
  @override
  NotificationState build() {
    return const NotificationState();
  }

  void setLoading() {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );
  }

  void setNotifications(List<NotificationModel> notifications) {
    state = state.copyWith(
      notifications: List.unmodifiable(notifications),
      isLoading: false,
      clearError: true,
    );
  }

  void addNotification(NotificationModel notification) {
    final exists = state.notifications.any(
      (item) => item.id == notification.id,
    );

    if (exists) return;

    state = state.copyWith(
      notifications: List.unmodifiable([
        notification,
        ...state.notifications,
      ]),
    );
  }

  void markAsRead(String notificationId) {
    final updated = state.notifications.map((notification) {
      if (notification.id == notificationId) {
        return notification.copyWith(isRead: true);
      }
      return notification;
    }).toList();

    state = state.copyWith(
      notifications: List.unmodifiable(updated),
    );
  }

  void markAllAsRead() {
    final updated = state.notifications
        .map((notification) => notification.copyWith(isRead: true))
        .toList();

    state = state.copyWith(
      notifications: List.unmodifiable(updated),
    );
  }

  void removeNotification(String notificationId) {
    final updated = state.notifications
        .where((item) => item.id != notificationId)
        .toList();

    state = state.copyWith(
      notifications: List.unmodifiable(updated),
    );
  }

  void clearAll() {
    state = state.copyWith(
      notifications: const [],
    );
  }

  void setError(String message) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: message,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void reset() {
    state = const NotificationState();
  }
}
