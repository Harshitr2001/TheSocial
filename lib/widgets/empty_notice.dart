import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class EmptyNotice extends StatelessWidget {
  const EmptyNotice({super.key, required this.title, this.hint, this.image});

  final String title;
  final String? hint;

  /// An illustration from assets/images.
  final String? image;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (image case final image?) ...[
              ExcludeSemantics(child: Image.asset(image, height: 180)),
              const SizedBox(height: 16),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (hint case final hint?) ...[
              const SizedBox(height: 6),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mutedText),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
