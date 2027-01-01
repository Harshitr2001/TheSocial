import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import 'firestore_helpers.dart';

class UserRepository {
  UserRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String uid) => _db.collection('users').doc(uid);

  Future<AppUser?> find(String uid) async => _toUser(await _user(uid).get());

  Stream<AppUser?> watch(String uid) => _user(uid).snapshots().map(_toUser);

  Future<void> create(AppUser user) => _user(user.uid).set(signedBy(user));

  Stream<List<AppUser>> watchFollowers(String uid) =>
      _user(uid).collection('followers').watchUsers();

  Stream<List<AppUser>> watchFollowings(String uid) =>
      _user(uid).collection('followings').watchUsers();

  Stream<bool> watchIsFollowing({required String me, required String other}) =>
      _user(me).collection('followings').doc(other).snapshots().map((doc) => doc.exists);

  Future<void> follow(AppUser me, AppUser other) {
    final batch = _db.batch()
      ..set(_user(other.uid).collection('followers').doc(me.uid), signedBy(me))
      ..set(_user(me.uid).collection('followings').doc(other.uid), signedBy(other));
    return batch.commit();
  }

  Future<void> unfollow({required String me, required String other}) {
    final batch = _db.batch()
      ..delete(_user(other).collection('followers').doc(me))
      ..delete(_user(me).collection('followings').doc(other));
    return batch.commit();
  }

  static AppUser? _toUser(JsonDoc doc) {
    final data = doc.data();
    return data == null ? null : AppUser.fromMap({...data, 'useruid': doc.id});
  }
}
