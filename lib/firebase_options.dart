import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Placeholder firebase_options.dart
///
/// TO FILL WITH ACTUAL VALUES:
/// 1. Install Firebase CLI (npm install -g firebase-tools)
/// 2. Activate FlutterFire CLI (dart pub global activate flutterfire_cli)
/// 3. Run: flutterfire configure
/// This will automatically overwrite this file with your actual Firebase API keys.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyDqvtBzLubtT9hU8VS3hgPjsFMgxI8AqdY',
        appId: '1:702324240719:web:f17628c15fb4ee5eb0d53a',
        messagingSenderId: '702324240719',
        projectId: 'careerx-8b7ef',
        authDomain: 'careerx-8b7ef.firebaseapp.com',
        storageBucket: 'careerx-8b7ef.firebasestorage.app',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: 'ANDROID_API_KEY_PLACEHOLDER',
          appId: 'ANDROID_APP_ID_PLACEHOLDER',
          messagingSenderId: 'SENDER_ID_PLACEHOLDER',
          projectId: 'PROJECT_ID_PLACEHOLDER',
        );
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return const FirebaseOptions(
          apiKey: 'IOS_API_KEY_PLACEHOLDER',
          appId: 'IOS_APP_ID_PLACEHOLDER',
          messagingSenderId: 'SENDER_ID_PLACEHOLDER',
          projectId: 'PROJECT_ID_PLACEHOLDER',
          iosBundleId: 'com.example.careerx',
        );
      case TargetPlatform.windows:
        throw UnsupportedError('Windows is not configured yet');
      case TargetPlatform.linux:
        throw UnsupportedError('Linux is not configured yet');
      case TargetPlatform.fuchsia:
        throw UnsupportedError('Fuchsia is not configured yet');
    }
  }
}
