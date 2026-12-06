
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/parent_entity.dart';
import '../models/parent_model.dart';
import 'auth_dependencies_provider.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.parent,
    this.errorMessage,
  });

  final AuthStatus status;
  final ParentModel? parent;
  final String? errorMessage;

  bool get isAuthenticated {
    return status == AuthStatus.authenticated &&
        parent != null;
  }

  AuthState copyWith({
    AuthStatus? status,
    ParentModel? parent,
    String? errorMessage,
    bool clearParent = false,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      parent: clearParent ? null : parent ?? this.parent,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}

final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    return const AuthState();
  }

  Future<void> initialize() async {
    state = state.copyWith(
      status: AuthStatus.loading,
      clearError: true,
    );

    try {
      final parent =
          await ref.read(getCurrentUserProvider).call();

      if (parent == null) {
        setUnauthenticated();
        return;
      }

      setAuthenticated(_toParentModel(parent));
    } catch (error) {
      setError(error.toString());
    }
  }

  Future<void> signInWithGoogle() async {
    state = state.copyWith(
      status: AuthStatus.loading,
      clearError: true,
    );

    try {
      final parent =
          await ref.read(signInWithGoogleProvider).call();

      setAuthenticated(_toParentModel(parent));
    } catch (error) {
      setError(error.toString());
      rethrow;
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(
      status: AuthStatus.loading,
      clearError: true,
    );

    try {
      await ref.read(signOutProvider).call();
      setUnauthenticated();
    } catch (error) {
      setError(error.toString());
      rethrow;
    }
  }

  void setLoading() {
    state = state.copyWith(
      status: AuthStatus.loading,
      clearError: true,
    );
  }

  void setAuthenticated(ParentModel parent) {
    state = AuthState(
      status: AuthStatus.authenticated,
      parent: parent,
    );
  }

  void setUnauthenticated() {
    state = const AuthState(
      status: AuthStatus.unauthenticated,
    );
  }

  void setError(String message) {
    state = state.copyWith(
      status: AuthStatus.error,
      errorMessage: message,
    );
  }

  void updateParent(ParentModel parent) {
    if (!state.isAuthenticated) return;

    state = state.copyWith(
      parent: parent,
      clearError: true,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  ParentModel _toParentModel(ParentEntity parent) {
    return ParentModel(
      id: parent.id,
      firebaseUid: parent.id,
      email: parent.email,
      displayName: parent.displayName,
      photoUrl: parent.photoUrl,
      createdAt: parent.createdAt,
    );
  }
}
