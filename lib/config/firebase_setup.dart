import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import 'app_config.dart';

// The same ports as in firebase.json. On an Android emulator the Firebase packages
// replace this host with 10.0.2.2, which is how it reaches the computer.
const _emulatorHost = '127.0.0.1';
const _authPort = 4221;
const _firestorePort = 4222;
const _storagePort = 4223;

Future<void> startFirebase(AppConfig config) async {
  await Firebase.initializeApp(options: config.firebaseOptions(defaultTargetPlatform));
  if (!config.useEmulators) return;

  await FirebaseAuth.instance.useAuthEmulator(_emulatorHost, _authPort);
  FirebaseFirestore.instance.useFirestoreEmulator(_emulatorHost, _firestorePort);
  await FirebaseStorage.instance.useStorageEmulator(_emulatorHost, _storagePort);
}

final _localHost = RegExp(r'^http://(127\.0\.0\.1|localhost|10\.0\.2\.2):');

/// Storage emulator links carry the host of the device that uploaded the file.
/// This points them at the host the current device can reach.
String reachableImageUrl(String url, {TargetPlatform? platform}) {
  final isAndroid = (platform ?? defaultTargetPlatform) == TargetPlatform.android;
  return url.replaceFirst(_localHost, 'http://${isAndroid ? '10.0.2.2' : _emulatorHost}:');
}
