import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/group_repository.dart';
import '../../models/app_user.dart';
import '../../models/group.dart';
import '../../models/reaction.dart';
import '../../state/session.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/empty_notice.dart';
import '../../widgets/feedback.dart';
import '../../widgets/message_bubble.dart';
import '../../widgets/message_composer.dart';
import '../../widgets/reaction_row.dart';
import '../../widgets/stream_view.dart';
import '../../widgets/user_avatar.dart';
import 'group_details_sheet.dart';

/// A group's messages for members, or an invitation to join for everyone else.
class GroupScreen extends StatelessWidget {
  const GroupScreen({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) {
    final me = context.read<Session>().me;
    return StreamView<bool>(
      open: () => context.read<GroupRepository>().watchIsMember(group.id, me.uid),
      loading: const Scaffold(body: Center(child: CircularProgressIndicator())),
      builder: (context, isMember) =>
          isMember ? _MemberView(group: group, me: me) : _JoinView(group: group, me: me),
    );
  }
}

class _JoinView extends StatelessWidget {
  const _JoinView({required this.group, required this.me});

  final Group group;
  final AppUser me;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(group.name)),
      body: Column(
        children: [
          const Expanded(
            child: EmptyNotice(
              image: 'assets/images/chatbox1.png',
              title: 'You are not in this group',
              hint: 'Only members can read and send messages.',
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () =>
                    runAction(context, () => context.read<GroupRepository>().join(me, group.id)),
                child: const Text('Join group'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberView extends StatelessWidget {
  const _MemberView({required this.group, required this.me});

  final Group group;
  final AppUser me;

  Future<void> _leave(BuildContext context) async {
    final groups = context.read<GroupRepository>();
    final navigator = Navigator.of(context);
    final agreed = await confirm(context, title: 'Leave ${group.name}?', action: 'Leave');
    if (!agreed || !context.mounted) return;
    if (await runAction(context, () => groups.leave(me, group.id))) navigator.pop();
  }

  Future<void> _sendSticker(BuildContext context) async {
    final groups = context.read<GroupRepository>();
    final sticker = await showShortSheet<Reaction>(
      context,
      title: 'Send a sticker',
      child: Builder(
        builder: (context) => ReactionRow(onPick: (reaction) => Navigator.pop(context, reaction)),
      ),
    );
    if (sticker == null || !context.mounted) return;
    await runAction(context, () => groups.sendSticker(me, group.id, sticker));
  }

  @override
  Widget build(BuildContext context) {
    final groups = context.read<GroupRepository>();
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(group.name, style: const TextStyle(fontSize: 17), overflow: TextOverflow.ellipsis),
            StreamView<List<AppUser>>(
              open: () => groups.watchMembers(group.id),
              loading: const SizedBox(height: 16),
              onError: const SizedBox(height: 16),
              builder: (_, members) => Text(
                members.length == 1 ? '1 member' : '${members.length} members',
                style: const TextStyle(fontSize: 12, color: AppColors.green),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Group details',
            onPressed: () => showGroupDetails(context, group),
            icon: const Icon(Icons.info_outline_rounded),
          ),
          IconButton(
            tooltip: 'Leave group',
            color: AppColors.red,
            onPressed: () => _leave(context),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamView<List<GroupMessage>>(
              open: () => groups.watchMessages(group.id),
              builder: (context, messages) => messages.isEmpty
                  ? const EmptyNotice(title: 'No messages yet. Say hello.')
                  : ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(12),
                      itemCount: messages.length,
                      itemBuilder: (_, index) => _MessageRow(
                        messages[index],
                        isMine: messages[index].author.uid == me.uid,
                      ),
                    ),
            ),
          ),
          MessageComposer(
            hint: 'Type a message',
            maxLength: Validators.messageMax,
            onSend: (text) => groups.sendText(me, group.id, text),
            leading: IconButton(
              tooltip: 'Stickers',
              onPressed: () => _sendSticker(context),
              icon: const Icon(Icons.emoji_emotions_outlined),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow(this.message, {required this.isMine});

  final GroupMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final sticker = message.sticker;
    return Row(
      mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!isMine) ...[UserAvatar(message.author, radius: 16), const SizedBox(width: 8)],
        Flexible(
          child: MessageBubble(
            isMine: isMine,
            sentAt: message.sentAt,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isMine)
                  Text(
                    message.author.name,
                    style: const TextStyle(fontSize: 12, color: AppColors.green),
                  ),
                if (sticker == null)
                  Text(message.text ?? '', style: const TextStyle(fontSize: 15))
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Image.asset(
                      sticker.asset,
                      height: 72,
                      semanticLabel: '${sticker.label} sticker',
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
