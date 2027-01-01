import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/group.dart';
import '../models/reaction.dart';
import 'firestore_helpers.dart';

class GroupRepository {
  GroupRepository(this._db);

  static const _messageLimit = 200;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _groups => _db.collection('chatrooms');

  CollectionReference<Map<String, dynamic>> _members(String groupId) =>
      _groups.doc(groupId).collection('members');

  CollectionReference<Map<String, dynamic>> _messages(String groupId) =>
      _groups.doc(groupId).collection('messages');

  Stream<List<Group>> watchGroups() => _groups
      .orderBy('time', descending: true)
      .snapshots()
      .map(
        (list) => [
          for (final doc in list.docs)
            Group(
              id: doc.id,
              name: doc.data()['roomname'] as String? ?? '',
              admin: AppUser.fromMap(doc.data()),
            ),
        ],
      );

  /// Creates the group with [me] as its admin and first member.
  Future<void> create(AppUser me, String name) {
    final group = _groups.doc();
    final batch = _db.batch()
      ..set(group, {...signedBy(me), 'roomname': name})
      ..set(_members(group.id).doc(me.uid), signedBy(me));
    return batch.commit();
  }

  Stream<bool> watchIsMember(String groupId, String uid) =>
      _members(groupId).doc(uid).snapshots().map((doc) => doc.exists);

  Stream<List<AppUser>> watchMembers(String groupId) => _members(groupId).watchUsers();

  Future<void> join(AppUser me, String groupId) => _members(groupId).doc(me.uid).set(signedBy(me));

  Future<void> leave(AppUser me, String groupId) => _members(groupId).doc(me.uid).delete();

  /// The latest messages, newest first.
  Stream<List<GroupMessage>> watchMessages(String groupId) => _messages(groupId)
      .orderBy('time', descending: true)
      .limit(_messageLimit)
      .snapshots()
      .map(
        (list) => [
          for (final doc in list.docs)
            GroupMessage(
              id: doc.id,
              author: AppUser.fromMap(doc.data()),
              sentAt: readTime(doc.data()['time']),
              text: doc.data()['message'] as String?,
              sticker: Reaction.byName(doc.data()['sticker']),
            ),
        ],
      );

  Future<void> sendText(AppUser me, String groupId, String text) =>
      _messages(groupId).add({...signedBy(me), 'message': text});

  Future<void> sendSticker(AppUser me, String groupId, Reaction sticker) =>
      _messages(groupId).add({...signedBy(me), 'sticker': sticker.name});
}
