
import '../../entities/parent_entity.dart';
import '../../repositories/auth_repository.dart';

class SignInWithGoogle {
  const SignInWithGoogle(this._repository);

  final AuthRepository _repository;

  Future<ParentEntity> call() {
    return _repository.signInWithGoogle();
  }
}
