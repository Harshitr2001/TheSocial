import 'app_user.dart';
import 'reaction.dart';

class Group {
  const Group({required this.id, required this.name, required this.admin});

  final String id;
  final String name;
  final AppUser admin;
}

/// Carries either [text] or a [sticker].
class GroupMessage {
  const GroupMessage({
    required this.id,
    required this.author,
    required this.sentAt,
    this.text,
    this.sticker,
  });

  final String id;
  final AppUser author;
  final DateTime sentAt;
  final String? text;
  final Reaction? sticker;
}
