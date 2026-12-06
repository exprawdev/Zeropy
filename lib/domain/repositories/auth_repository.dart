
import '../entities/parent_entity.dart';

abstract class AuthRepository {
  Future<ParentEntity?> getCurrentUser();

  Future<ParentEntity> signInWithGoogle();

  Future<void> signOut();

  Future<bool> isAuthenticated();

  Future<void> deleteAccount();
}
