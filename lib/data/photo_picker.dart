import 'dart:io';

import 'package:image_picker/image_picker.dart';

/// Opens the camera or the gallery. Returns null when the user cancels.
class PhotoPicker {
  final _picker = ImagePicker();

  Future<File?> pick(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    return picked == null ? null : File(picked.path);
  }
}
