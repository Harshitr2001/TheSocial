import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shown instead of the app when its settings are missing.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key, required this.problems});

  final List<String> problems;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'theSocial is not configured',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              for (final problem in problems) Text('•  $problem'),
              const SizedBox(height: 16),
              const Text(
                'Copy .env.example to .env and run the app with '
                '--dart-define-from-file=.env. The README has the steps.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
