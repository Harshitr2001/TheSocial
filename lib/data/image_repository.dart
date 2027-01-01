import 'dart:io';
import 'dart:math';

import 'package:firebase_storage/firebase_storage.dart';

typedef StoredImage = ({String url, String path});

class ImageRepository {
  ImageRepository(this._storage);

  final FirebaseStorage _storage;
  final _random = Random.secure();

  Future<StoredImage> uploadPostImage(String uid, File file) => _upload('posts/$uid', file);

  Future<StoredImage> uploadAvatar(String uid, File file) => _upload('avatars/$uid', file);

  Future<void> delete(String path) => _storage.ref(path).delete();

  Future<StoredImage> _upload(String folder, File file) async {
    final extension = file.path.split('.').last.toLowerCase();
    final contentType = switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'gif' => 'image/gif',
      'heic' => 'image/heic',
      _ => 'image/jpeg',
    };
    final name = '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';
    final reference = _storage.ref('$folder/$name.$extension');
    await reference.putFile(file, SettableMetadata(contentType: contentType));
    return (url: await reference.getDownloadURL(), path: reference.fullPath);
  }
}
