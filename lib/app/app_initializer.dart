
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../firebase_options.dart';
import 'app_config.dart';

class AppInitializer {
  AppInitializer._();

  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    await _validateConfiguration();

    if (AppConfig.enableDebugLogs && kDebugMode) {
      debugPrint('Zeropy initialization completed.');
    }
  }

  static Future<void> _validateConfiguration() async {
    if (AppConfig.appName.isEmpty) {
      throw StateError('Application name is not configured.');
    }

    if (AppConfig.maxConnectedDevices <= 0) {
      throw StateError('Invalid connected device limit.');
    }

    if (AppConfig.connectionTimeoutSeconds <= 0 ||
        AppConfig.receiveTimeoutSeconds <= 0) {
      throw StateError('Invalid network timeout configuration.');
    }

    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase initialization failed.');
    }
  }
}
