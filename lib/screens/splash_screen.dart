import 'package:flutter/material.dart';

import '../utils/error_text.dart';
import '../widgets/two_tone_title.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: TwoToneTitle('The', 'Social', size: 32)));
  }
}

/// Shown when the login is fine but the profile could not be loaded.
class ProfileErrorScreen extends StatelessWidget {
  const ProfileErrorScreen({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onLogOut,
  });

  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TwoToneTitle('The', 'Social', size: 32),
              const SizedBox(height: 24),
              Text(errorText(error), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(onPressed: onRetry, child: const Text('Try again')),
              TextButton(onPressed: onLogOut, child: const Text('Log out')),
            ],
          ),
        ),
      ),
    );
  }
}
