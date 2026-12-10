import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto_flutter/firebase_options.dart';

void main() {
  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
    TargetPlatform.windows,
  ]) {
    test('Demo-only Firebase options preserve original $platform support', () {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final options = DefaultFirebaseOptions.currentPlatform;
      expect(options.projectId, 'demo-registro-portfolio');
      expect(options.apiKey, 'demo-emulator-key');
      expect(
        options.appId,
        contains(
          platform == TargetPlatform.android
              ? ':android:'
              : platform == TargetPlatform.windows
              ? ':web:'
              : ':ios:',
        ),
      );
    });
  }
  test('Linux retains the original unsupported configuration', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect(
      () => DefaultFirebaseOptions.currentPlatform,
      throwsUnsupportedError,
    );
  });
}
