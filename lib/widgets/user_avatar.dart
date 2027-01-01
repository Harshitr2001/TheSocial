import 'package:flutter/material.dart';

import '../config/firebase_setup.dart';
import '../models/app_user.dart';
import '../theme/app_colors.dart';

/// A round profile picture. Shows the first letter of the name while there is no picture.
class UserAvatar extends StatelessWidget {
  const UserAvatar(this.user, {super.key, this.radius = 20});

  final AppUser user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = user.imageUrl;
    final hasImage = url != null && url.isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.outline,
      foregroundImage: hasImage ? NetworkImage(reachableImageUrl(url)) : null,
      onForegroundImageError: hasImage ? (_, _) {} : null,
      child: Text(
        user.name.characters.first.toUpperCase(),
        style: TextStyle(
          fontSize: radius * 0.8,
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
      ),
    );
  }
}
