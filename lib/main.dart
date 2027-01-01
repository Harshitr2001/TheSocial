import 'package:flutter/material.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'config/firebase_setup.dart';
import 'screens/config_error_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const config = AppConfig.fromEnvironment;
  final problems = config.problems();
  if (problems.isNotEmpty) {
    runApp(ConfigErrorApp(problems: problems));
    return;
  }

  await startFirebase(config);
  runApp(TheSocialApp(dependencies: Dependencies.firebase(config)));
}
