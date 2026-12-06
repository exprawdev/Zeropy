
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'auth_startup_gate.dart';
import '../screens/auth/sign_in_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String startup = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String devices = '/devices';
  static const String pairing = '/pairing';
  static const String remoteCamera = '/remote-camera';
  static const String soundAround = '/sound-around';
  static const String liveScreen = '/live-screen';
  static const String typedText = '/typed-text';
  static const String liveLocation = '/live-location';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String account = '/account';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.startup,
  routes: [
    GoRoute(
      path: AppRoutes.startup,
      builder: (context, state) => const AuthStartupGate(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const SignInScreen(),
    ),
    GoRoute(
      path: AppRoutes.dashboard,
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.devices,
      builder: (context, state) => const RoutePlaceholder(
        title: 'Connected Devices',
      ),
    ),
    GoRoute(
      path: AppRoutes.pairing,
      builder: (context, state) => const RoutePlaceholder(
        title: 'Device Pairing',
      ),
    ),
    GoRoute(
      path: AppRoutes.remoteCamera,
      builder: (context, state) => const RoutePlaceholder(
        title: 'Remote Camera',
      ),
    ),
    GoRoute(
      path: AppRoutes.soundAround,
      builder: (context, state) => const RoutePlaceholder(
        title: 'Sound Around',
      ),
    ),
    GoRoute(
      path: AppRoutes.liveScreen,
      builder: (context, state) => const RoutePlaceholder(
        title: 'Live Screen',
      ),
    ),
    GoRoute(
      path: AppRoutes.typedText,
      builder: (context, state) => const RoutePlaceholder(
        title: 'Typed Text',
      ),
    ),
    GoRoute(
      path: AppRoutes.liveLocation,
      builder: (context, state) => const RoutePlaceholder(
        title: 'Live Location',
      ),
    ),
    GoRoute(
      path: AppRoutes.notifications,
      builder: (context, state) => const RoutePlaceholder(
        title: 'Notifications',
      ),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const RoutePlaceholder(
        title: 'Settings',
      ),
    ),
    GoRoute(
      path: AppRoutes.account,
      builder: (context, state) => const RoutePlaceholder(
        title: 'Account',
      ),
    ),
  ],
);

class RoutePlaceholder extends StatelessWidget {
  const RoutePlaceholder({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text(
          '$title page is under development.',
        ),
      ),
    );
  }
}
