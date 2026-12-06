
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Zeropy Firebase configuration is not available for Web.',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;

      default:
        throw UnsupportedError(
          'Zeropy Firebase configuration is only available for Android.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCzu_w1mF-VvKf3cUuE1h71IhkCwCJTWa4',
    appId: '1:121671921635:android:340c80ddb678581d2b7ad6',
    messagingSenderId: '121671921635',
    projectId: 'zeropy-dev',
    storageBucket: 'zeropy-dev.firebasestorage.app',
  );
}
