import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../data/post_repository.dart';
import '../../models/post.dart';
import '../../state/session.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/empty_notice.dart';
import '../../widgets/feedback.dart';
import '../../widgets/message_composer.dart';
import '../../widgets/stream_view.dart';
import '../../widgets/user_avatar.dart';
import '../profile/profile_screen.dart';

Future<void> showCommentsSheet(BuildContext context, Post post) =>
    showTallSheet(context, title: 'Comments', child: _Comments(post));

class _Comments extends StatelessWidget {
  const _Comments(this.post);

  final Post post;

  @override
  Widget build(BuildContext context) {
    final posts = context.read<PostRepository>();
    final me = context.read<Session>().me;
    return Column(
      children: [
        Expanded(
          child: StreamView<List<Comment>>(
            open: () => posts.watchComments(post.id),
            builder: (context, comments) => comments.isEmpty
                ? const EmptyNotice(title: 'No comments yet')
                : ListView.builder(
                    itemCount: comments.length,
                    itemBuilder: (context, index) => _CommentTile(post, comments[index]),
                  ),
          ),
        ),
        MessageComposer(
          hint: 'Add a comment',
          maxLength: Validators.commentMax,
          onSend: (text) => posts.addComment(me, post.id, text),
        ),
      ],
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile(this.post, this.comment);

  final Post post;
  final Comment comment;

  Future<void> _delete(BuildContext context) async {
    final posts = context.read<PostRepository>();
    final agreed = await confirm(context, title: 'Delete this comment?', action: 'Delete');
    if (!agreed || !context.mounted) return;
    await runAction(context, () => posts.deleteComment(post.id, comment));
  }

  @override
  Widget build(BuildContext context) {
    final isMine = comment.author.uid == context.read<Session>().me.uid;
    return ListTile(
      leading: UserAvatar(comment.author, radius: 18),
      title: Text.rich(
        TextSpan(
          text: comment.author.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          children: [
            TextSpan(
              text: '  ${timeago.format(comment.postedAt)}',
              style: const TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 12,
                color: AppColors.mutedText,
              ),
            ),
          ],
        ),
      ),
      subtitle: Text(comment.text, style: const TextStyle(color: AppColors.text)),
      trailing: isMine
          ? IconButton(
              tooltip: 'Delete comment',
              onPressed: () => _delete(context),
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
            )
          : null,
      onTap: isMine ? null : () => openProfile(context, comment.author.uid),
    );
  }
}
