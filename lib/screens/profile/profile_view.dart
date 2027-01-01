import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/post_repository.dart';
import '../../data/user_repository.dart';
import '../../models/app_user.dart';
import '../../models/post.dart';
import '../../theme/app_colors.dart';
import '../../widgets/empty_notice.dart';
import '../../widgets/stored_image.dart';
import '../../widgets/stream_view.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/user_list_sheet.dart';

/// The picture, counts and posts of a user.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key, required this.user, this.email, this.actions});

  final AppUser user;

  /// Only passed for the signed-in user. Other people's emails are private.
  final String? email;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final users = context.read<UserRepository>();
    return StreamView<List<Post>>(
      open: () => context.read<PostRepository>().watchPostsBy(user.uid),
      builder: (context, posts) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            sliver: SliverList.list(
              children: [
                Center(child: UserAvatar(user, radius: 52)),
                const SizedBox(height: 12),
                Text(
                  user.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                if (email case final email?)
                  Text(
                    email,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.mutedText),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _PeopleCount(
                      title: 'Followers',
                      emptyText: 'No followers yet',
                      open: () => users.watchFollowers(user.uid),
                    ),
                    const SizedBox(width: 10),
                    _PeopleCount(
                      title: 'Followings',
                      emptyText: 'Not following anyone yet',
                      open: () => users.watchFollowings(user.uid),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _CountBox(title: 'Posts', value: '${posts.length}'),
                    ),
                  ],
                ),
                if (actions case final actions?) ...[const SizedBox(height: 16), actions],
              ],
            ),
          ),
          if (posts.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyNotice(image: 'assets/icons/nodata.png', title: 'No posts yet'),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 240,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemCount: posts.length,
                itemBuilder: (context, index) => ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: StoredImageView(url: posts[index].imageUrl, label: posts[index].caption),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A live count that opens the list of people behind it.
class _PeopleCount extends StatelessWidget {
  const _PeopleCount({required this.title, required this.emptyText, required this.open});

  final String title;
  final String emptyText;
  final Stream<List<AppUser>> Function() open;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: StreamView<List<AppUser>>(
        open: open,
        loading: _CountBox(title: title, value: ''),
        onError: _CountBox(title: title, value: '–'),
        builder: (context, users) => _CountBox(
          title: title,
          value: '${users.length}',
          onTap: () => showUserListSheet(context, title: title, emptyText: emptyText, open: open),
        ),
      ),
    );
  }
}

class _CountBox extends StatelessWidget {
  const _CountBox({required this.title, required this.value, this.onTap});

  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.panel,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text(title, style: const TextStyle(fontSize: 12, color: AppColors.mutedText)),
            ],
          ),
        ),
      ),
    );
  }
}
