import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/chat_repository.dart';
import '../../state/session.dart';
import '../../widgets/feedback.dart';

/// Asks first, then hides the chat for the signed-in user. Returns whether it was deleted.
Future<bool> confirmDeleteChat(BuildContext context, String chatId) async {
  final chats = context.read<ChatRepository>();
  final me = context.read<Session>().me;
  final agreed = await confirm(
    context,
    title: 'Delete this chat?',
    details: 'It is removed for you only. The other person keeps their copy.',
    action: 'Delete',
  );
  if (!agreed || !context.mounted) return false;
  return runAction(context, () => chats.clearFor(me.uid, chatId));
}
