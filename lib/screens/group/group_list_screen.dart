import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/group_repository.dart';
import '../../models/group.dart';
import '../../theme/app_colors.dart';
import '../../widgets/empty_notice.dart';
import '../../widgets/stream_view.dart';
import '../../widgets/two_tone_title.dart';
import 'group_details_sheet.dart';
import 'group_screen.dart';
import 'new_group_sheet.dart';

class GroupListScreen extends StatelessWidget {
  const GroupListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const TwoToneTitle('Group', 'Chats')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New group',
        onPressed: () => showNewGroupSheet(context),
        child: const Icon(Icons.add_rounded),
      ),
      body: StreamView<List<Group>>(
        open: () => context.read<GroupRepository>().watchGroups(),
        builder: (context, groups) => groups.isEmpty
            ? const EmptyNotice(
                image: 'assets/images/chatbox1.png',
                title: 'No groups yet',
                hint: 'Tap + to create the first one.',
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                itemCount: groups.length,
                itemBuilder: (context, index) => _GroupTile(groups[index]),
              ),
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile(this.group);

  final Group group;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.background,
          child: Icon(Icons.group_rounded, color: AppColors.blue),
        ),
        title: Text(
          group.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Admin: ${group.admin.name}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.mutedText),
        ),
        trailing: IconButton(
          tooltip: 'Group details',
          onPressed: () => showGroupDetails(context, group),
          icon: const Icon(Icons.info_outline_rounded),
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => GroupScreen(group: group)),
        ),
      ),
    );
  }
}
