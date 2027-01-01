import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

typedef JsonDoc = DocumentSnapshot<Map<String, dynamic>>;

/// A time set by the server is null until the write is confirmed, so "now" stands in for it.
DateTime readTime(Object? value) => value is Timestamp ? value.toDate() : DateTime.now();

Map<String, dynamic> signedBy(AppUser user) => {
  ...user.toMap(),
  'time': FieldValue.serverTimestamp(),
};

extension UserList on Query<Map<String, dynamic>> {
  Stream<List<AppUser>> watchUsers() => orderBy(
    'time',
  ).snapshots().map((list) => [for (final doc in list.docs) AppUser.fromMap(doc.data())]);
}
