import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat.dart';
import 'firestore_helpers.dart';

class ChatRepository {
  ChatRepository(this._db);

  static const deletedPreview = 'Message deleted';
  static const _messageLimit = 200;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _chat(String id) => _db.collection('chats').doc(id);

  CollectionReference<Map<String, dynamic>> _messages(String chatId) =>
      _chat(chatId).collection('messages');

  Stream<List<Chat>> watchChats(String uid) => _db
      .collection('chats')
      .where('participants', arrayContains: uid)
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map(
        (list) => [
          for (final doc in list.docs)
            if (_toChat(doc) case final chat? when chat.isVisibleTo(uid)) chat,
        ],
      );

  Stream<Chat?> watchChat(String chatId) => _chat(chatId).snapshots().map(_toChat);

  /// The latest messages, newest first. Messages up to [after] are left out.
  Stream<List<ChatMessage>> watchMessages(String chatId, {DateTime? after}) {
    Query<Map<String, dynamic>> query = _messages(chatId).orderBy('time', descending: true);
    if (after != null) query = query.where('time', isGreaterThan: Timestamp.fromDate(after));
    return query
        .limit(_messageLimit)
        .snapshots()
        .map(
          (list) => [
            for (final doc in list.docs)
              ChatMessage(
                id: doc.id,
                text: doc.data()['message'] as String? ?? '',
                from: doc.data()['from'] as String? ?? '',
                sentAt: readTime(doc.data()['time']),
              ),
          ],
        );
  }

  Future<void> send({required String from, required String to, required String text}) {
    final chatId = Chat.idFor(from, to);
    final batch = _db.batch()
      ..set(_chat(chatId), {
        'participants': Chat.participantsOf(from, to),
        'lastMessage': text,
        'lastFrom': from,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true))
      ..set(_messages(chatId).doc(), {
        'message': text,
        'from': from,
        'time': FieldValue.serverTimestamp(),
      });
    return batch.commit();
  }

  /// [isLatest] also takes the text out of the chat list.
  Future<void> deleteMessage(String chatId, String messageId, {required bool isLatest}) {
    final batch = _db.batch()..delete(_messages(chatId).doc(messageId));
    if (isLatest) batch.update(_chat(chatId), {'lastMessage': deletedPreview});
    return batch.commit();
  }

  /// Hides the chat and its history for [uid]. The other person keeps their copy.
  Future<void> clearFor(String uid, String chatId) =>
      _chat(chatId).update({'clearedAt.$uid': FieldValue.serverTimestamp()});

  static Chat? _toChat(JsonDoc doc) {
    final data = doc.data();
    if (data == null) return null;
    final cleared = data['clearedAt'] as Map<String, dynamic>? ?? const {};
    return Chat(
      id: doc.id,
      participants: List<String>.from(data['participants'] as List),
      lastMessage: data['lastMessage'] as String? ?? '',
      lastFrom: data['lastFrom'] as String? ?? '',
      updatedAt: readTime(data['updatedAt']),
      clearedAt: cleared.map((uid, time) => MapEntry(uid, readTime(time))),
    );
  }
}
