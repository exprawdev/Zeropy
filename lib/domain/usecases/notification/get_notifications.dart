
import '../../entities/notification_entity.dart';
import '../../repositories/notification_repository.dart';

class GetNotifications {
  const GetNotifications(this._repository);

  final NotificationRepository _repository;

  Future<List<NotificationEntity>> call({
    int limit = 50,
    bool unreadOnly = false,
  }) {
    return _repository.getNotifications(
      limit: limit,
      unreadOnly: unreadOnly,
    );
  }
}
