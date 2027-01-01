import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/user_repository.dart';
import '../models/app_user.dart';
import '../state/session.dart';
import 'feedback.dart';
import 'stream_view.dart';

/// Follows or unfollows [user]. Empty for the signed-in user's own row.
class FollowButton extends StatelessWidget {
  const FollowButton(this.user, {super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final me = context.read<Session>().me;
    final users = context.read<UserRepository>();
    if (user.uid == me.uid) return const SizedBox.shrink();

    return StreamView<bool>(
      key: ValueKey(user.uid),
      open: () => users.watchIsFollowing(me: me.uid, other: user.uid),
      loading: const SizedBox(width: 96, height: 44),
      onError: const SizedBox.shrink(),
      builder: (context, isFollowing) => isFollowing
          ? OutlinedButton(
              onPressed: () => runAction(
                context,
                () => users.unfollow(me: me.uid, other: user.uid),
                success: 'You unfollowed ${user.name}',
              ),
              child: const Text('Unfollow'),
            )
          : FilledButton(
              onPressed: () => runAction(
                context,
                () => users.follow(me, user),
                success: 'You follow ${user.name}',
              ),
              child: const Text('Follow'),
            ),
    );
  }
}
