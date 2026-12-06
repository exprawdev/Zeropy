
import '../../repositories/notification_repository.dart';

class MarkAllNotificationsAsRead {
  const MarkAllNotificationsAsRead(this._repository);

  final NotificationRepository _repository;

  Future<void> call() {
    return _repository.markAllAsRead();
  }
}
