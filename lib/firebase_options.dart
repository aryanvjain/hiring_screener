import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web is not configured.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Only Android is configured for now.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDqn9Gb9nGocPBug5ugc4VgOeDWNTjljqw',
    appId: '1:1013864476419:android:82e96b3e86d1d9513f4336',
    messagingSenderId: '1013864476419',
    projectId: 'hiring-screener-gdg',
    storageBucket: 'hiring-screener-gdg.firebasestorage.app',
  );
}
