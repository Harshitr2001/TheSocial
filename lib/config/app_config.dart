import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Settings passed with `--dart-define-from-file=.env`. See `.env.example`.
class AppConfig {
  const AppConfig({
    required this.useEmulators,
    this.projectId = '',
    this.messagingSenderId = '',
    this.storageBucket = '',
    this.androidApiKey = '',
    this.androidAppId = '',
    this.iosApiKey = '',
    this.iosAppId = '',
    this.googleWebClientId = '',
    this.googleIosClientId = '',
  });

  static const fromEnvironment = AppConfig(
    useEmulators: bool.fromEnvironment('USE_EMULATORS'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
    messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
    androidApiKey: String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
    androidAppId: String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
    iosApiKey: String.fromEnvironment('FIREBASE_IOS_API_KEY'),
    iosAppId: String.fromEnvironment('FIREBASE_IOS_APP_ID'),
    googleWebClientId: String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
    googleIosClientId: String.fromEnvironment('GOOGLE_IOS_CLIENT_ID'),
  );

  final bool useEmulators;
  final String projectId;
  final String messagingSenderId;
  final String storageBucket;
  final String androidApiKey;
  final String androidAppId;
  final String iosApiKey;
  final String iosAppId;
  final String googleWebClientId;
  final String googleIosClientId;

  /// Google sign-in needs a real Firebase project, so the emulators never offer it.
  bool googleSignInEnabled(TargetPlatform platform) {
    if (useEmulators || googleWebClientId.isEmpty) return false;
    return switch (platform) {
      TargetPlatform.android => true,
      TargetPlatform.iOS => googleIosClientId.isNotEmpty,
      _ => false,
    };
  }

  /// What is wrong with the settings, or an empty list when the app can start.
  List<String> problems({TargetPlatform? platform, bool releaseBuild = kReleaseMode}) {
    if (useEmulators) {
      return [if (releaseBuild) 'USE_EMULATORS must be false in a release build.'];
    }
    final isIos = (platform ?? defaultTargetPlatform) == TargetPlatform.iOS;
    final required = {
      'FIREBASE_PROJECT_ID': projectId,
      'FIREBASE_MESSAGING_SENDER_ID': messagingSenderId,
      'FIREBASE_STORAGE_BUCKET': storageBucket,
      if (isIos) 'FIREBASE_IOS_API_KEY': iosApiKey else 'FIREBASE_ANDROID_API_KEY': androidApiKey,
      if (isIos) 'FIREBASE_IOS_APP_ID': iosAppId else 'FIREBASE_ANDROID_APP_ID': androidAppId,
    };
    return [
      for (final entry in required.entries)
        if (entry.value.isEmpty) '${entry.key} is missing.',
    ];
  }

  FirebaseOptions firebaseOptions(TargetPlatform platform) {
    final isIos = platform == TargetPlatform.iOS;
    if (useEmulators) {
      // A `demo-` project exists only in the emulators and has no cloud resources.
      return FirebaseOptions(
        // Not a real key. The iOS SDK refuses to start unless it has this shape.
        apiKey: 'AdemoKeyForLocalEmulatorsOnly0000000000',
        appId: '1:000000000000:${isIos ? 'ios' : 'android'}:0000000000000000',
        messagingSenderId: '000000000000',
        projectId: 'demo-thesocial',
        storageBucket: 'demo-thesocial.appspot.com',
      );
    }
    return FirebaseOptions(
      apiKey: isIos ? iosApiKey : androidApiKey,
      appId: isIos ? iosAppId : androidAppId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket,
      iosBundleId: 'com.example.thesocial',
      iosClientId: googleIosClientId.isEmpty ? null : googleIosClientId,
    );
  }
}
