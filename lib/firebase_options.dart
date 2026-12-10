// Local emulator configuration only. No production Firebase identifiers or keys.
import 'package:firebase_core/firebase_core.dart';
class DefaultFirebaseOptions {
  static const currentPlatform = FirebaseOptions(
    apiKey: 'demo-emulator-key',
    appId: '1:1234567890:android:0000000000000000000000',
    messagingSenderId: '1234567890',
    projectId: 'demo-registro-portfolio',
    authDomain: 'localhost',
    storageBucket: 'demo-registro-portfolio.appspot.com',
  );
}
