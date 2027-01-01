import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../data/photo_picker.dart';
import 'app_sheet.dart';

/// Lets the user take or choose a photo. Returns null when they cancel.
Future<File?> choosePhoto(BuildContext context, {required String title}) async {
  final picker = context.read<PhotoPicker>();
  final messenger = ScaffoldMessenger.of(context);
  final source = await showShortSheet<ImageSource>(
    context,
    title: title,
    child: Builder(
      builder: (context) => Column(
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Camera'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Gallery'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;
  try {
    return await picker.pick(source);
  } on Exception {
    final place = source == ImageSource.camera ? 'camera' : 'gallery';
    messenger.showSnackBar(
      SnackBar(content: Text('Could not open the $place. Check the app\'s permissions.')),
    );
    return null;
  }
}
