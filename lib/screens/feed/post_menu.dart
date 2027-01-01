import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/post_repository.dart';
import '../../models/post.dart';
import '../../utils/validators.dart';
import '../../widgets/feedback.dart';

enum _PostAction { edit, delete }

/// Edit and delete, shown on the signed-in user's own posts.
class PostMenu extends StatelessWidget {
  const PostMenu(this.post, {super.key});

  final Post post;

  Future<void> _run(BuildContext context, _PostAction action) async {
    final posts = context.read<PostRepository>();
    switch (action) {
      case _PostAction.edit:
        final caption = await showDialog<String>(
          context: context,
          builder: (_) => _CaptionDialog(post.caption),
        );
        if (caption == null || caption == post.caption || !context.mounted) return;
        await runAction(context, () => posts.editCaption(post, caption));
      case _PostAction.delete:
        final agreed = await confirm(context, title: 'Delete this post?', action: 'Delete');
        if (!agreed || !context.mounted) return;
        await runAction(context, () => posts.delete(post), success: 'Post deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_PostAction>(
      tooltip: 'Post options',
      onSelected: (action) => _run(context, action),
      itemBuilder: (_) => const [
        PopupMenuItem(value: _PostAction.edit, child: Text('Edit caption')),
        PopupMenuItem(value: _PostAction.delete, child: Text('Delete post')),
      ],
    );
  }
}

class _CaptionDialog extends StatefulWidget {
  const _CaptionDialog(this.caption);

  final String caption;

  @override
  State<_CaptionDialog> createState() => _CaptionDialogState();
}

class _CaptionDialogState extends State<_CaptionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _caption = TextEditingController(text: widget.caption);

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) Navigator.pop(context, _caption.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit caption'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _caption,
          autofocus: true,
          validator: Validators.caption,
          maxLength: Validators.captionMax,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
