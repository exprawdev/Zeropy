
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/parent_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/parent_api_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._authService, {
    ParentApiService? parentApiService,
  }) : _parentApiService =
            parentApiService ?? ParentApiService();

  final FirebaseAuthService _authService;
  final ParentApiService _parentApiService;

  @override
  Future<ParentEntity?> getCurrentUser() async {
    final user = _authService.currentUser;

    if (user == null) {
      return null;
    }

    await _parentApiService.syncParent();

    return _mapUser(user);
  }

  @override
  Future<ParentEntity> signInWithGoogle() async {
    final credential = await _authService.signInWithGoogle();
    final user = credential.user;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Firebase did not return an authenticated user.',
      );
    }

    await _parentApiService.syncParent();

    return _mapUser(user);
  }

  @override
  Future<void> signOut() {
    return _authService.signOut();
  }

  @override
  Future<bool> isAuthenticated() async {
    return _authService.currentUser != null;
  }

  @override
  Future<void> deleteAccount() {
    return _authService.deleteAccount();
  }

  ParentEntity _mapUser(User user) {
    return ParentEntity(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified,
      createdAt: user.metadata.creationTime,
    );
  }
}
