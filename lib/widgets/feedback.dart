import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/error_text.dart';

/// Runs [action] and reports a failure, or [success], in a snack bar.
/// Returns whether it worked.
Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  void show(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));

  try {
    await action();
    if (success != null && messenger.mounted) show(success);
    return true;
  } on Exception catch (error) {
    if (messenger.mounted) show(errorText(error));
    return false;
  }
}

/// Asks before something that cannot be undone.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String action,
  String? details,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: details == null ? null : Text(details),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.red,
            foregroundColor: AppColors.text,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return answer ?? false;
}
