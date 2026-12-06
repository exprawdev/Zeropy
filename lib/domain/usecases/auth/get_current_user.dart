
import '../../entities/parent_entity.dart';
import '../../repositories/auth_repository.dart';

class GetCurrentUser {
  const GetCurrentUser(this._repository);

  final AuthRepository _repository;

  Future<ParentEntity?> call() {
    return _repository.getCurrentUser();
  }
}
