/// A user as others see them. Posts, likes, comments, follows and groups store a copy of these fields.
class AppUser {
  const AppUser({required this.uid, required this.name, this.imageUrl});

  AppUser.fromMap(Map<String, dynamic> data)
    : uid = data['useruid'] as String? ?? '',
      name = data['username'] as String? ?? 'Unknown user',
      imageUrl = data['userimage'] as String?;

  final String uid;
  final String name;
  final String? imageUrl;

  Map<String, dynamic> toMap() => {'useruid': uid, 'username': name, 'userimage': imageUrl};
}
