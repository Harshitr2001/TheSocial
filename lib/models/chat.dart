class Chat {
  const Chat({
    required this.id,
    required this.participants,
    required this.lastMessage,
    required this.lastFrom,
    required this.updatedAt,
    required this.clearedAt,
  });

  /// Both user ids, sorted and joined with '_'. The security rules rely on this.
  static String idFor(String uid, String otherUid) => participantsOf(uid, otherUid).join('_');

  static List<String> participantsOf(String uid, String otherUid) => [uid, otherUid]..sort();

  final String id;
  final List<String> participants;
  final String lastMessage;
  final String lastFrom;
  final DateTime updatedAt;

  /// When each user last deleted the chat. Older messages are hidden for that user.
  final Map<String, DateTime> clearedAt;

  String otherThan(String uid) => participants.firstWhere((id) => id != uid);

  bool isVisibleTo(String uid) {
    final cleared = clearedAt[uid];
    return cleared == null || updatedAt.isAfter(cleared);
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.from,
    required this.sentAt,
  });

  final String id;
  final String text;
  final String from;
  final DateTime sentAt;
}
