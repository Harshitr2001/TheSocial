import 'app_user.dart';
import 'reaction.dart';

class Post {
  const Post({
    required this.id,
    required this.author,
    required this.caption,
    required this.imageUrl,
    required this.postedAt,
    this.imagePath,
  });

  final String id;
  final AppUser author;
  final String caption;
  final String imageUrl;
  final DateTime postedAt;

  /// Where the picture is stored. Missing on posts made by version 1.0.
  final String? imagePath;
}

class Comment {
  const Comment({
    required this.id,
    required this.author,
    required this.text,
    required this.postedAt,
  });

  final String id;
  final AppUser author;
  final String text;
  final DateTime postedAt;
}

/// The awards of one post, by the id of the user who gave them.
typedef Awards = Map<String, Reaction>;
