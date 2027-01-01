import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/session.dart';
import '../../theme/app_colors.dart';
import '../../widgets/feedback.dart';

class LogOutButton extends StatelessWidget {
  const LogOutButton({super.key});

  Future<void> _logOut(BuildContext context) async {
    final session = context.read<Session>();
    final agreed = await confirm(context, title: 'Log out of theSocial?', action: 'Log out');
    if (agreed && context.mounted) await runAction(context, session.logOut);
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Log out',
      color: AppColors.green,
      onPressed: () => _logOut(context),
      icon: const Icon(Icons.logout_rounded),
    );
  }
}
