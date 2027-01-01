import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/user_repository.dart';
import '../../models/app_user.dart';
import '../../state/session.dart';
import '../../widgets/empty_notice.dart';
import '../../widgets/follow_button.dart';
import '../../widgets/stream_view.dart';
import '../../widgets/two_tone_title.dart';
import '../chat/chat_screen.dart';
import 'profile_view.dart';

Future<void> openProfile(BuildContext context, String uid) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ProfileScreen(uid: uid)));

/// Any user's profile, opened from a post, comment, like, follow or chat.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final isMe = uid == context.read<Session>().me.uid;
    return Scaffold(
      appBar: AppBar(title: const TwoToneTitle('The', 'Social')),
      body: StreamView<AppUser?>(
        open: () => context.read<UserRepository>().watch(uid),
        builder: (context, user) => user == null
            ? const EmptyNotice(title: 'This profile no longer exists')
            : ProfileView(user: user, actions: isMe ? null : _ProfileActions(user)),
      ),
    );
  }
}

class _ProfileActions extends StatelessWidget {
  const _ProfileActions(this.user);

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FollowButton(user),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: () => openChat(context, user),
          icon: const Icon(Icons.message_rounded, size: 18),
          label: const Text('Message'),
        ),
      ],
    );
  }
}
