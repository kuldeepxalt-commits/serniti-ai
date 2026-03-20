// File generated manually from Firebase Console credentials.
// Project: serenova-ai-c8db9

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macOS.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // 🌐 Web configuration
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCjOdQNPcqU2Lc0dsXdJZIVS5lLxucvYA4',
    authDomain: 'serenova-ai-c8db9.firebaseapp.com',
    projectId: 'serenova-ai-c8db9',
    storageBucket: 'serenova-ai-c8db9.firebasestorage.app',
    messagingSenderId: '947823079110',
    appId: '1:947823079110:web:618a59fb6e8815ad5231c7',
    measurementId: 'G-Y4NG427PPL',
  );

  // 🤖 Android configuration
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDDIcTi9Q-GYa2Vdhq0k1oaoIJ7T2mDNO0',
    appId: '1:947823079110:android:c973ef60ca50ec6d5231c7',
    messagingSenderId: '947823079110',
    projectId: 'serenova-ai-c8db9',
    storageBucket: 'serenova-ai-c8db9.firebasestorage.app',
  );

  // 🍎 iOS — Download GoogleService-Info.plist from Firebase Console
  // and replace placeholder values below with actual iOS credentials.
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_IOS_API_KEY',
    appId: 'REPLACE_WITH_IOS_APP_ID',
    messagingSenderId: '947823079110',
    projectId: 'serenova-ai-c8db9',
    storageBucket: 'serenova-ai-c8db9.firebasestorage.app',
    iosClientId: 'REPLACE_WITH_IOS_CLIENT_ID',
    iosBundleId: 'com.serenova.ai',
  );
}
