import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/post_repository.dart';
import '../../models/app_user.dart';
import '../../models/post.dart';
import '../../state/session.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/feedback.dart';
import '../../widgets/reaction_row.dart';
import '../../widgets/stream_view.dart';
import '../../widgets/user_list_sheet.dart';
import 'comments_sheet.dart';

/// The row under a post: like, comment and award, each with its live count.
class PostActions extends StatelessWidget {
  const PostActions(this.post, {super.key});

  final Post post;

  static const _placeholder = SizedBox(width: 64, height: 48);

  @override
  Widget build(BuildContext context) {
    final posts = context.read<PostRepository>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          StreamView<List<AppUser>>(
            open: () => posts.watchLikes(post.id),
            loading: _placeholder,
            onError: _placeholder,
            builder: (context, likes) => _LikeButton(post: post, likes: likes),
          ),
          StreamView<List<Comment>>(
            open: () => posts.watchComments(post.id),
            loading: _placeholder,
            onError: _placeholder,
            builder: (context, comments) => TextButton.icon(
              onPressed: () => showCommentsSheet(context, post),
              icon: const Icon(
                Icons.chat_bubble_outline_rounded,
                color: AppColors.blue,
                semanticLabel: 'Comments',
              ),
              label: Text('${comments.length}', style: const TextStyle(color: AppColors.text)),
            ),
          ),
          const Spacer(),
          StreamView<Awards>(
            open: () => posts.watchAwards(post.id),
            loading: _placeholder,
            onError: _placeholder,
            builder: (context, awards) => _AwardButton(post: post, awards: awards),
          ),
        ],
      ),
    );
  }
}

class _LikeButton extends StatelessWidget {
  const _LikeButton({required this.post, required this.likes});

  final Post post;
  final List<AppUser> likes;

  @override
  Widget build(BuildContext context) {
    final me = context.read<Session>().me;
    final posts = context.read<PostRepository>();
    final isLiked = likes.any((user) => user.uid == me.uid);
    return Row(
      children: [
        IconButton(
          tooltip: isLiked ? 'Unlike' : 'Like',
          color: AppColors.red,
          onPressed: () => runAction(
            context,
            () => isLiked ? posts.unlike(me, post.id) : posts.like(me, post.id),
          ),
          icon: Icon(isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded),
        ),
        Semantics(
          label: 'See likes',
          child: TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(36, 44),
              padding: const EdgeInsets.only(right: 8),
              alignment: Alignment.centerLeft,
            ),
            onPressed: () => showUserListSheet(
              context,
              title: 'Likes',
              emptyText: 'No likes yet',
              open: () => posts.watchLikes(post.id),
            ),
            child: Text('${likes.length}', style: const TextStyle(color: AppColors.text)),
          ),
        ),
      ],
    );
  }
}

class _AwardButton extends StatelessWidget {
  const _AwardButton({required this.post, required this.awards});

  final Post post;
  final Awards awards;

  Future<void> _choose(BuildContext context) async {
    final me = context.read<Session>().me;
    final posts = context.read<PostRepository>();
    final mine = awards[me.uid];
    final picked = await showShortSheet(
      context,
      title: mine == null ? 'Give an award' : 'Your award. Tap it again to take it back',
      child: Builder(
        builder: (context) =>
            ReactionRow(selected: mine, onPick: (reaction) => Navigator.pop(context, reaction)),
      ),
    );
    if (picked == null || !context.mounted) return;
    await runAction(
      context,
      () => picked == mine ? posts.removeAward(me, post.id) : posts.giveAward(me, post.id, picked),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kinds = awards.values.toSet().take(3);
    return Semantics(
      label: '${awards.length} awards. Give an award',
      excludeSemantics: true,
      button: true,
      child: TextButton(
        onPressed: () => _choose(context),
        child: awards.isEmpty
            ? const Row(
                children: [
                  Icon(Icons.emoji_events_outlined, color: AppColors.yellow),
                  SizedBox(width: 6),
                  Text('Award', style: TextStyle(color: AppColors.text)),
                ],
              )
            : Row(
                children: [
                  for (final kind in kinds)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Image.asset(kind.asset, height: 22),
                    ),
                  const SizedBox(width: 2),
                  Text('${awards.length}', style: const TextStyle(color: AppColors.text)),
                ],
              ),
      ),
    );
  }
}
