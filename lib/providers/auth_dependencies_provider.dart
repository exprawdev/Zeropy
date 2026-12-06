
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/auth_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/auth/get_current_user.dart';
import '../domain/usecases/auth/is_authenticated.dart';
import '../domain/usecases/auth/sign_in_with_google.dart';
import '../domain/usecases/auth/sign_out.dart';
import '../services/firebase_auth_service.dart';

final firebaseAuthServiceProvider =
    Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(firebaseAuthServiceProvider),
  );
});

final signInWithGoogleProvider = Provider<SignInWithGoogle>((ref) {
  return SignInWithGoogle(
    ref.watch(authRepositoryProvider),
  );
});

final signOutProvider = Provider<SignOut>((ref) {
  return SignOut(
    ref.watch(authRepositoryProvider),
  );
});

final getCurrentUserProvider = Provider<GetCurrentUser>((ref) {
  return GetCurrentUser(
    ref.watch(authRepositoryProvider),
  );
});

final isAuthenticatedProvider = Provider<IsAuthenticated>((ref) {
  return IsAuthenticated(
    ref.watch(authRepositoryProvider),
  );
});
