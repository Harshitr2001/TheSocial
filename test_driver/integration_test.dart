import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Saves the screenshots taken by the integration test in build/screenshots.
Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    final file = await File('build/screenshots/$name.png').create(recursive: true);
    await file.writeAsBytes(bytes);
    return true;
  },
);
