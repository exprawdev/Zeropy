
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/parent_model.dart';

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
}
