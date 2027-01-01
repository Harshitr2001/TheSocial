import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/group_repository.dart';
import '../../models/app_user.dart';
import '../../models/group.dart';
import '../../state/session.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/stream_view.dart';
import '../../widgets/user_avatar.dart';
import '../profile/profile_screen.dart';

Future<void> showGroupDetails(BuildContext context, Group group) =>
    showTallSheet(context, title: group.name, height: 0.55, child: _GroupDetails(group));

class _GroupDetails extends StatelessWidget {
  const _GroupDetails(this.group);

  final Group group;

  @override
  Widget build(BuildContext context) {
    final groups = context.read<GroupRepository>();
    final myUid = context.read<Session>().me.uid;
    return ListView(
      children: [
        const _Heading('Admin'),
        _PersonTile(group.admin),
        const _Heading('Members'),
        StreamView<bool>(
          open: () => groups.watchIsMember(group.id, myUid),
          builder: (context, isMember) => isMember
              ? StreamView<List<AppUser>>(
                  open: () => groups.watchMembers(group.id),
                  builder: (context, members) =>
                      Column(children: [for (final member in members) _PersonTile(member)]),
                )
              : const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('Join the group to see its members.'),
                ),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.mutedText, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile(this.user);

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: UserAvatar(user),
      title: Text(user.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () => openProfile(context, user.uid),
    );
  }
}
