import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thesocial/config/app_config.dart';
import 'package:thesocial/config/firebase_setup.dart';

void main() {
  const android = TargetPlatform.android;
  const ios = TargetPlatform.iOS;

  test('emulators need no keys but are refused in a release build', () {
    const config = AppConfig(useEmulators: true);
    expect(config.problems(platform: ios), isEmpty);
    expect(config.problems(platform: ios, releaseBuild: true), hasLength(1));
    expect(config.firebaseOptions(ios).projectId, startsWith('demo-'));
  });

  test('a real project needs the keys of the current platform', () {
    const config = AppConfig(
      useEmulators: false,
      projectId: 'p',
      messagingSenderId: '1',
      storageBucket: 'b',
      androidApiKey: 'k',
      androidAppId: 'a',
    );
    expect(config.problems(platform: android), isEmpty);
    expect(config.problems(platform: ios), [
      'FIREBASE_IOS_API_KEY is missing.',
      'FIREBASE_IOS_APP_ID is missing.',
    ]);
  });

  test('Google sign-in is offered only with a real project and its client ids', () {
    const emulators = AppConfig(useEmulators: true, googleWebClientId: 'web');
    const webOnly = AppConfig(useEmulators: false, googleWebClientId: 'web');
    expect(emulators.googleSignInEnabled(android), isFalse);
    expect(webOnly.googleSignInEnabled(android), isTrue);
    expect(webOnly.googleSignInEnabled(ios), isFalse);
  });

  test('emulator pictures point at the host the device can reach', () {
    const local = 'http://127.0.0.1:4223/v0/b/x';
    expect(reachableImageUrl(local, platform: android), 'http://10.0.2.2:4223/v0/b/x');
    expect(reachableImageUrl('http://10.0.2.2:4223/v0/b/x', platform: ios), local);
    const real = 'https://firebasestorage.googleapis.com/v0/b/x';
    expect(reachableImageUrl(real, platform: android), real);
  });
}
