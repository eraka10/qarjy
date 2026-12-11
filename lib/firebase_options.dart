// Firebase жобасының конфигурациясы (qarjy-ffa57).
// Мәндер android/app/google-services.json файлынан алынған.
// Қажет болса, `flutterfire configure` командасымен қайта құруға болады.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Qarjy тек Android платформасына бапталған.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Qarjy тек Android платформасына бапталған.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBloIr2Wtk-skM5ZLpV26wTKNqLYV4xYik',
    appId: '1:135072735870:android:b7b016bca5f8b3a1a7ee2f',
    messagingSenderId: '135072735870',
    projectId: 'qarjy-ffa57',
    storageBucket: 'qarjy-ffa57.firebasestorage.app',
  );
}
