import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/chat_repository.dart';
import '../../models/app_user.dart';
import '../../models/chat.dart';
import '../../state/session.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/empty_notice.dart';
import '../../widgets/feedback.dart';
import '../../widgets/message_bubble.dart';
import '../../widgets/message_composer.dart';
import '../../widgets/stream_view.dart';
import '../../widgets/user_avatar.dart';
import '../profile/profile_screen.dart';
import 'delete_chat.dart';

Future<void> openChat(BuildContext context, AppUser other) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ChatScreen(other: other)));

/// A direct chat with [other].
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, required this.other});

  final AppUser other;

  @override
  Widget build(BuildContext context) {
    final me = context.read<Session>().me;
    final chats = context.read<ChatRepository>();
    final chatId = Chat.idFor(me.uid, other.uid);

    // The chat document does not exist until the first message is sent.
    return StreamView<Chat?>(
      open: () => chats.watchChat(chatId),
      builder: (context, chat) => Scaffold(
        appBar: AppBar(
          title: InkWell(
            onTap: () => openProfile(context, other.uid),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                UserAvatar(other, radius: 16),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    other.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (chat != null)
              IconButton(
                tooltip: 'Delete chat',
                onPressed: () async {
                  final deleted = await confirmDeleteChat(context, chatId);
                  if (deleted && context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: StreamView<List<ChatMessage>>(
                key: ValueKey(chat?.clearedAt[me.uid]),
                open: () => chats.watchMessages(chatId, after: chat?.clearedAt[me.uid]),
                builder: (context, messages) => _Messages(chatId, messages, myUid: me.uid),
              ),
            ),
            MessageComposer(
              hint: 'Type a message',
              maxLength: Validators.messageMax,
              onSend: (text) => chats.send(from: me.uid, to: other.uid, text: text),
            ),
          ],
        ),
      ),
      loading: const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}

class _Messages extends StatelessWidget {
  const _Messages(this.chatId, this.messages, {required this.myUid});

  final String chatId;
  final List<ChatMessage> messages;
  final String myUid;

  Future<void> _delete(BuildContext context, ChatMessage message) async {
    final chats = context.read<ChatRepository>();
    final agreed = await confirm(
      context,
      title: 'Delete this message?',
      details: 'It is removed for both of you.',
      action: 'Delete',
    );
    if (!agreed || !context.mounted) return;
    final isLatest = messages.first.id == message.id;
    await runAction(context, () => chats.deleteMessage(chatId, message.id, isLatest: isLatest));
  }

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) return const EmptyNotice(title: 'No messages yet. Say hello.');
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final isMine = message.from == myUid;
        return Row(
          key: ValueKey(message.id),
          mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (isMine)
              IconButton(
                tooltip: 'Delete message',
                onPressed: () => _delete(context, message),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColors.mutedText,
                ),
              ),
            Flexible(
              child: MessageBubble(
                isMine: isMine,
                sentAt: message.sentAt,
                child: Text(message.text, style: const TextStyle(fontSize: 15)),
              ),
            ),
          ],
        );
      },
    );
  }
}
