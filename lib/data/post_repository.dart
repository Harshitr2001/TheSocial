import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/post.dart';
import '../models/reaction.dart';
import 'firestore_helpers.dart';
import 'image_repository.dart';

class PostRepository {
  PostRepository(this._db, this._images);

  final FirebaseFirestore _db;
  final ImageRepository _images;

  CollectionReference<Map<String, dynamic>> get _posts => _db.collection('posts');

  Stream<List<Post>> watchFeed({required int limit}) =>
      _watchPosts(_posts.orderBy('time', descending: true).limit(limit));

  Stream<List<Post>> watchPostsBy(String uid) =>
      _watchPosts(_posts.where('useruid', isEqualTo: uid).orderBy('time', descending: true));

  Future<void> create(AppUser me, {required File image, required String caption}) async {
    final stored = await _images.uploadPostImage(me.uid, image);
    try {
      await _posts.add({
        ...signedBy(me),
        'caption': caption,
        'postimage': stored.url,
        'imagePath': stored.path,
      });
    } catch (_) {
      await _deleteImage(stored.path);
      rethrow;
    }
  }

  Future<void> editCaption(Post post, String caption) =>
      _posts.doc(post.id).update({'caption': caption});

  Future<void> delete(Post post) async {
    await _posts.doc(post.id).delete();
    if (post.imagePath case final path?) await _deleteImage(path);
  }

  Stream<List<AppUser>> watchLikes(String postId) => _likes(postId).watchUsers();

  Future<void> like(AppUser me, String postId) => _likes(postId).doc(me.uid).set(signedBy(me));

  Future<void> unlike(AppUser me, String postId) => _likes(postId).doc(me.uid).delete();

  Stream<List<Comment>> watchComments(String postId) => _comments(postId)
      .orderBy('time')
      .snapshots()
      .map(
        (list) => [
          for (final doc in list.docs)
            Comment(
              id: doc.id,
              author: AppUser.fromMap(doc.data()),
              text: doc.data()['comment'] as String? ?? '',
              postedAt: readTime(doc.data()['time']),
            ),
        ],
      );

  Future<void> addComment(AppUser me, String postId, String text) =>
      _comments(postId).add({...signedBy(me), 'comment': text});

  Future<void> deleteComment(String postId, Comment comment) =>
      _comments(postId).doc(comment.id).delete();

  Stream<Awards> watchAwards(String postId) => _awards(postId).snapshots().map((list) {
    final awards = <String, Reaction>{};
    for (final doc in list.docs) {
      if (Reaction.byName(doc.data()['award']) case final award?) awards[doc.id] = award;
    }
    return awards;
  });

  Future<void> giveAward(AppUser me, String postId, Reaction award) => _awards(
    postId,
  ).doc(me.uid).set({'award': award.name, 'useruid': me.uid, 'time': FieldValue.serverTimestamp()});

  Future<void> removeAward(AppUser me, String postId) => _awards(postId).doc(me.uid).delete();

  CollectionReference<Map<String, dynamic>> _likes(String postId) =>
      _posts.doc(postId).collection('likes');

  CollectionReference<Map<String, dynamic>> _comments(String postId) =>
      _posts.doc(postId).collection('comments');

  CollectionReference<Map<String, dynamic>> _awards(String postId) =>
      _posts.doc(postId).collection('rewards');

  /// The post itself is already gone or was never saved, so a leftover picture is only logged.
  Future<void> _deleteImage(String path) async {
    try {
      await _images.delete(path);
    } on FirebaseException catch (error) {
      debugPrint('Could not delete $path: ${error.code}');
    }
  }

  static Stream<List<Post>> _watchPosts(Query<Map<String, dynamic>> query) =>
      query.snapshots().map((list) => [for (final doc in list.docs) _toPost(doc.id, doc.data())]);

  static Post _toPost(String id, Map<String, dynamic> data) => Post(
    id: id,
    author: AppUser.fromMap(data),
    caption: data['caption'] as String? ?? '',
    imageUrl: data['postimage'] as String? ?? '',
    imagePath: data['imagePath'] as String?,
    postedAt: readTime(data['time']),
  );
}
