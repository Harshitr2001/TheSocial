import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../../config/app_config.dart';
import '../../state/session.dart';
import '../../theme/app_colors.dart';
import '../../widgets/feedback.dart';
import 'log_in_sheet.dart';
import 'sign_up_sheet.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final showGoogle = context.read<AppConfig>().googleSignInEnabled(defaultTargetPlatform);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.5, 0.9],
            colors: [AppColors.background, AppColors.panel],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset(
                      'assets/images/login.png',
                      height: constraints.maxHeight * 0.45,
                      excludeFromSemantics: true,
                    ),
                    const _Tagline(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () => showSignUpSheet(context),
                          icon: const Icon(Icons.mail_outline),
                          label: const Text('Sign up with email'),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => showLogInSheet(context),
                          child: const Text('Log in'),
                        ),
                        if (showGoogle) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () =>
                                runAction(context, context.read<Session>().logInWithGoogle),
                            icon: const FaIcon(FontAwesomeIcons.google, size: 18),
                            label: const Text('Continue with Google'),
                          ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
                    const Text(
                      "By continuing you agree to theSocial's Terms of Services & Privacy Policy",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tagline extends StatelessWidget {
  const _Tagline();

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        text: 'Are ',
        children: [
          TextSpan(
            text: 'You Social ',
            style: TextStyle(color: AppColors.blue),
          ),
          TextSpan(text: '?'),
        ],
      ),
      style: TextStyle(fontSize: 34, height: 1.2, fontWeight: FontWeight.bold),
    );
  }
}
