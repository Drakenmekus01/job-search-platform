// File: lib/firebase_options.dart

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
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA9L9mYKyXkk8mioVNm8912kWKOPUnYGWY',
    authDomain: 'informal-job-matching-platform.firebaseapp.com',
    projectId: 'informal-job-matching-platform',
    storageBucket: 'informal-job-matching-platform.firebasestorage.app',
    messagingSenderId: '64977123071',
    appId: '1:64977123071:web:9fb0413343bd2c42fd7eca',
    measurementId: 'G-4S41X1CB8Z',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA9L9mYKyXkk8mioVNm8912kWKOPUnYGWY',
    projectId: 'informal-job-matching-platform',
    storageBucket: 'informal-job-matching-platform.firebasestorage.app',
    messagingSenderId: '64977123071',
    appId: '1:64977123071:web:9fb0413343bd2c42fd7eca',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA9L9mYKyXkk8mioVNm8912kWKOPUnYGWY',
    projectId: 'informal-job-matching-platform',
    storageBucket: 'informal-job-matching-platform.firebasestorage.app',
    messagingSenderId: '64977123071',
    appId: '1:64977123071:web:9fb0413343bd2c42fd7eca',
    iosBundleId: 'com.example.informalJobsearchSystem',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyA9L9mYKyXkk8mioVNm8912kWKOPUnYGWY',
    projectId: 'informal-job-matching-platform',
    storageBucket: 'informal-job-matching-platform.firebasestorage.app',
    messagingSenderId: '64977123071',
    appId: '1:64977123071:web:9fb0413343bd2c42fd7eca',
    iosBundleId: 'com.example.informalJobsearchSystem',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyA9L9mYKyXkk8mioVNm8912kWKOPUnYGWY',
    projectId: 'informal-job-matching-platform',
    storageBucket: 'informal-job-matching-platform.firebasestorage.app',
    messagingSenderId: '64977123071',
    appId: '1:64977123071:web:9fb0413343bd2c42fd7eca',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyA9L9mYKyXkk8mioVNm8912kWKOPUnYGWY',
    projectId: 'informal-job-matching-platform',
    storageBucket: 'informal-job-matching-platform.firebasestorage.app',
    messagingSenderId: '64977123071',
    appId: '1:64977123071:web:9fb0413343bd2c42fd7eca',
  );
}
