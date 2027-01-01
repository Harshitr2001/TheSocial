import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../data/chat_repository.dart';
import '../../data/user_repository.dart';
import '../../models/app_user.dart';
import '../../models/chat.dart';
import '../../state/session.dart';
import '../../theme/app_colors.dart';
import '../../widgets/empty_notice.dart';
import '../../widgets/stream_view.dart';
import '../../widgets/two_tone_title.dart';
import '../../widgets/user_avatar.dart';
import '../group/group_list_screen.dart';
import '../home/log_out_button.dart';
import 'chat_screen.dart';
import 'delete_chat.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final me = context.read<Session>().me;
    return Scaffold(
      appBar: AppBar(title: const TwoToneTitle('Chat', 'List'), actions: const [LogOutButton()]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const GroupListScreen()),
        ),
        icon: const Icon(Icons.group_rounded),
        label: const Text('Group chats'),
      ),
      body: StreamView<List<Chat>>(
        open: () => context.read<ChatRepository>().watchChats(me.uid),
        builder: (context, chats) => chats.isEmpty
            ? const EmptyNotice(
                image: 'assets/images/chatbox.png',
                title: 'No chats yet',
                hint: 'Open a profile and tap Message to start one.',
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                itemCount: chats.length,
                itemBuilder: (context, index) =>
                    _ChatTile(key: ValueKey(chats[index].id), chats[index], myUid: me.uid),
              ),
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  const _ChatTile(this.chat, {super.key, required this.myUid});

  final Chat chat;
  final String myUid;

  @override
  Widget build(BuildContext context) {
    final otherUid = chat.otherThan(myUid);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: StreamView<AppUser?>(
        open: () => context.read<UserRepository>().watch(otherUid),
        loading: const SizedBox(height: 72),
        builder: (context, found) {
          final other = found ?? AppUser(uid: otherUid, name: 'Unknown user');
          final prefix = chat.lastFrom == myUid ? 'You: ' : '';
          return ListTile(
            contentPadding: const EdgeInsets.only(left: 12, right: 4),
            leading: UserAvatar(other, radius: 24),
            title: Text(
              other.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$prefix${chat.lastMessage}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
                Text(
                  timeago.format(chat.updatedAt),
                  style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
                ),
              ],
            ),
            trailing: IconButton(
              tooltip: 'Delete chat',
              onPressed: () => confirmDeleteChat(context, chat.id),
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
            ),
            onTap: () => openChat(context, other),
          );
        },
      ),
    );
  }
}
