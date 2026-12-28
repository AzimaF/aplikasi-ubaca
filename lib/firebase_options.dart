import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Konfigurasi Firebase untuk aplikasi Ubaca.
///
/// Ganti nilai `YOUR_...` di bawah dengan konfigurasi dari Firebase Console:
/// Project Settings -> Your apps -> Web app (atau jalankan `flutterfire configure`).
class DefaultFirebaseOptions {
  static bool get isConfigured {
    const opts = web;
    return !opts.apiKey.startsWith('YOUR_') &&
        !opts.projectId.startsWith('YOUR_') &&
        !opts.appId.startsWith('YOUR_');
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCATru89Ik00Ekz41mqgQ_qHFvTTSvHU2Y',
    appId: '1:217121378280:web:3e6249051b76fa0f171e5d',
    messagingSenderId: '217121378280',
    projectId: 'aplikasi-ubaca',
    authDomain: 'aplikasi-ubaca.firebaseapp.com',
    storageBucket: 'aplikasi-ubaca.firebasestorage.app',
    measurementId: 'G-VS83W8032G',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCATru89Ik00Ekz41mqgQ_qHFvTTSvHU2Y',
    appId: '1:217121378280:web:3e6249051b76fa0f171e5d',
    messagingSenderId: '217121378280',
    projectId: 'aplikasi-ubaca',
    storageBucket: 'aplikasi-ubaca.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.firebasestorage.app',
    iosBundleId: 'com.example.ubaca',
  );
}
