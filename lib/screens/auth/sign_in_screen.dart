
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';

class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.status == AuthStatus.loading;

    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.shield_rounded,
                  size: 76,
                  color: Color(0xFF1675C8),
                ),
                const SizedBox(height: 24),
                const Text(
                  'ZEROPY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Parent Account',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 48),
                const Text(
                  'Sign in to your account',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Use your Google account to access Zeropy Parent.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: isLoading
                        ? null
                        : () async {
                            try {
                              await ref
                                  .read(authProvider.notifier)
                                  .signInWithGoogle();
                            } catch (_) {
                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ref.read(authProvider)
                                            .errorMessage ??
                                        'Google sign-in failed.',
                                  ),
                                ),
                              );
                            }
                          },
                    icon: const Icon(Icons.login),
                    label: Text(
                      isLoading
                          ? 'Signing in...'
                          : 'Continue with Google',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1675C8),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          Colors.blueGrey,
                    ),
                  ),
                ),
                if (isLoading) ...[
                  const SizedBox(height: 24),
                  const CircularProgressIndicator(
                    color: Color(0xFF1675C8),
                  ),
                ],
                if (authState.status == AuthStatus.error &&
                    authState.errorMessage != null) ...[
                  const SizedBox(height: 20),
                  Text(
                    authState.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 40),
                const Text(
                  'By continuing, you agree to use Zeropy responsibly '
                  'and only with proper device-owner authorization.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
