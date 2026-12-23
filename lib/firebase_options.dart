// File placeholder sebelum Anda menjalankan `flutterfire configure`.
// Setelah menjalankan `flutterfire configure` di folder ballboy_app,
// file ini akan ditimpa otomatis dengan konfigurasi proyek Firebase Anda.
// ignore_for_file: type=lint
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
      default:
        throw UnsupportedError(
          'Aplikasi ini dikonfigurasi untuk Android. Jalankan flutterfire configure jika butuh platform lain.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBLwaQk8DE4Xn6vPFSIwLD3mljoPKTsxSE',
    appId: '1:148272471935:android:8e793acb9a5ed56bbb444a',
    messagingSenderId: '148272471935',
    projectId: 'ballboy-app',
    storageBucket: 'ballboy-app.firebasestorage.app',
  );
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDRlxPawCpsE-pOROL0K-h4o75booSNpLs',
    appId: '1:148272471935:web:7b0021d6ff954988bb444a',
    messagingSenderId: '148272471935',
    projectId: 'ballboy-app',
    authDomain: 'ballboy-app.firebaseapp.com',
    storageBucket: 'ballboy-app.firebasestorage.app',
    measurementId: 'G-VJPL0ZCZ1D',
  );
}
