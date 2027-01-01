import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The app's white and blue wordmark style, also used for the tab titles.
class TwoToneTitle extends StatelessWidget {
  const TwoToneTitle(this.first, this.second, {super.key, this.size = 20});

  final String first;
  final String second;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: first,
        children: [
          TextSpan(
            text: second,
            style: const TextStyle(color: AppColors.blue),
          ),
        ],
      ),
      style: TextStyle(fontSize: size, fontWeight: FontWeight.bold, color: AppColors.text),
    );
  }
}
