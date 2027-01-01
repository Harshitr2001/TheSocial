import 'package:flutter/material.dart';

import '../config/firebase_setup.dart';
import '../theme/app_colors.dart';

/// A square uploaded picture, cropped to fill its space.
class StoredImageView extends StatelessWidget {
  const StoredImageView({super.key, required this.url, required this.label});

  final String url;
  final String label;

  static const _placeholder = ColoredBox(color: AppColors.background, child: SizedBox.expand());

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Image.network(
        reachableImageUrl(url),
        fit: BoxFit.cover,
        semanticLabel: label,
        loadingBuilder: (_, child, progress) => progress == null ? child : _placeholder,
        errorBuilder: (_, _, _) => const ColoredBox(
          color: AppColors.background,
          child: Center(child: Icon(Icons.broken_image_outlined, color: AppColors.mutedText)),
        ),
      ),
    );
  }
}
