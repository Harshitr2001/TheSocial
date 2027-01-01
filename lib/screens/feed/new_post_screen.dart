import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/post_repository.dart';
import '../../state/session.dart';
import '../../utils/validators.dart';
import '../../widgets/feedback.dart';
import '../../widgets/photo_source_sheet.dart';

class NewPostScreen extends StatefulWidget {
  const NewPostScreen({super.key, required this.photo});

  final File photo;

  @override
  State<NewPostScreen> createState() => _NewPostScreenState();
}

class _NewPostScreenState extends State<NewPostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _caption = TextEditingController();
  late File _photo = widget.photo;
  bool _isSharing = false;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _reselect() async {
    final photo = await choosePhoto(context, title: 'Choose another photo');
    if (photo != null && mounted) setState(() => _photo = photo);
  }

  Future<void> _share() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSharing = true);
    final shared = await runAction(
      context,
      () => context.read<PostRepository>().create(
        context.read<Session>().me,
        image: _photo,
        caption: _caption.text.trim(),
      ),
      success: 'Your post is live',
    );
    if (!mounted) return;
    if (shared) {
      Navigator.pop(context);
    } else {
      setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New post')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.file(_photo, fit: BoxFit.cover, semanticLabel: 'Chosen photo'),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isSharing ? null : _reselect,
                  child: const Text('Choose another'),
                ),
              ),
              TextFormField(
                controller: _caption,
                validator: Validators.caption,
                maxLength: Validators.captionMax,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Caption'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _isSharing ? null : _share,
                child: _isSharing
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Share'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
