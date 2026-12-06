
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import 'app_routes.dart';

class AuthStartupGate extends ConsumerStatefulWidget {
  const AuthStartupGate({super.key});

  @override
  ConsumerState<AuthStartupGate> createState() =>
      _AuthStartupGateState();
}

class _AuthStartupGateState
    extends ConsumerState<AuthStartupGate> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(authProvider.notifier).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    if (authState.status == AuthStatus.initial ||
        authState.status == AuthStatus.loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (authState.status == AuthStatus.authenticated) {
      return const RoutePlaceholder(
        title: 'Dashboard',
      );
    }

    if (authState.status == AuthStatus.unauthenticated) {
      return const RoutePlaceholder(
        title: 'Sign In',
      );
    }

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
              ),
              const SizedBox(height: 16),
              const Text(
                'Unable to restore your session.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                authState.errorMessage ?? 'Unknown error',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref
                      .read(authProvider.notifier)
                      .initialize();
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
