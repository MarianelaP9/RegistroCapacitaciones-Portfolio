// Emulator-only options for the same platforms declared in the original project.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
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
        throw UnsupportedError(
          'The original project did not configure Firebase for Linux.',
        );
      default:
        throw UnsupportedError('Unsupported original Firebase platform.');
    }
  }

  static const web = FirebaseOptions(
    apiKey: 'demo-emulator-key',
    appId: '1:1234567890:web:0000000000000000000000',
    messagingSenderId: '1234567890',
    projectId: 'demo-registro-portfolio',
    authDomain: 'localhost',
    storageBucket: 'demo-registro-portfolio.appspot.com',
  );
  static const android = FirebaseOptions(
    apiKey: 'demo-emulator-key',
    appId: '1:1234567890:android:0000000000000000000000',
    messagingSenderId: '1234567890',
    projectId: 'demo-registro-portfolio',
    storageBucket: 'demo-registro-portfolio.appspot.com',
  );
  static const ios = FirebaseOptions(
    apiKey: 'demo-emulator-key',
    appId: '1:1234567890:ios:0000000000000000000000',
    messagingSenderId: '1234567890',
    projectId: 'demo-registro-portfolio',
    storageBucket: 'demo-registro-portfolio.appspot.com',
    iosBundleId: 'cl.portfolio.registrocapacitaciones',
  );
  static const macos = FirebaseOptions(
    apiKey: 'demo-emulator-key',
    appId: '1:1234567890:ios:0000000000000000000001',
    messagingSenderId: '1234567890',
    projectId: 'demo-registro-portfolio',
    storageBucket: 'demo-registro-portfolio.appspot.com',
    iosBundleId: 'cl.portfolio.registrocapacitaciones',
  );
  static const windows = FirebaseOptions(
    apiKey: 'demo-emulator-key',
    appId: '1:1234567890:web:0000000000000000000001',
    messagingSenderId: '1234567890',
    projectId: 'demo-registro-portfolio',
    authDomain: 'localhost',
    storageBucket: 'demo-registro-portfolio.appspot.com',
  );
}
