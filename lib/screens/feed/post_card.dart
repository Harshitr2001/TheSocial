import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../models/post.dart';
import '../../state/session.dart';
import '../../theme/app_colors.dart';
import '../../widgets/stored_image.dart';
import '../../widgets/user_avatar.dart';
import '../profile/profile_screen.dart';
import 'post_actions.dart';
import 'post_menu.dart';

class PostCard extends StatelessWidget {
  const PostCard(this.post, {super.key});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final isMine = post.author.uid == context.read<Session>().me.uid;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: const EdgeInsets.only(left: 12, right: 4),
            leading: UserAvatar(post.author),
            title: Text(
              post.author.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              timeago.format(post.postedAt),
              style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
            ),
            trailing: isMine ? PostMenu(post) : null,
            onTap: isMine ? null : () => openProfile(context, post.author.uid),
          ),
          StoredImageView(url: post.imageUrl, label: post.caption),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Text(
              post.caption,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          PostActions(post),
        ],
      ),
    );
  }
}
