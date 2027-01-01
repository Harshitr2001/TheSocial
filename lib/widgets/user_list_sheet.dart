import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../screens/profile/profile_screen.dart';
import 'app_sheet.dart';
import 'empty_notice.dart';
import 'follow_button.dart';
import 'stream_view.dart';
import 'user_avatar.dart';

/// A live list of users with follow buttons: likes, followers and followings.
Future<void> showUserListSheet(
  BuildContext context, {
  required String title,
  required String emptyText,
  required Stream<List<AppUser>> Function() open,
}) {
  return showTallSheet(
    context,
    title: title,
    height: 0.55,
    child: StreamView<List<AppUser>>(
      open: open,
      builder: (context, users) => users.isEmpty
          ? EmptyNotice(title: emptyText)
          : ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) => ListTile(
                leading: UserAvatar(users[index]),
                title: Text(users[index].name, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: FollowButton(users[index]),
                onTap: () => openProfile(context, users[index].uid),
              ),
            ),
    ),
  );
}
