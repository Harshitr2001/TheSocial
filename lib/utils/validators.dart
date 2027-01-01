/// Form checks. The same limits are enforced by firestore.rules.
abstract final class Validators {
  static const captionMax = 100;
  static const commentMax = 500;
  static const messageMax = 1000;
  static const nameMax = 30;
  static const groupNameMax = 40;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? email(String? value) =>
      _email.hasMatch(value?.trim() ?? '') ? null : 'Enter a valid email address';

  static String? password(String? value) =>
      (value ?? '').length < 6 ? 'Use at least 6 characters' : null;

  static String? requiredPassword(String? value) =>
      (value ?? '').isEmpty ? 'Enter your password' : null;

  static String? name(String? value) => _atLeast(value, 2, 'Enter a username');

  static String? caption(String? value) => _atLeast(value, 3, 'Write a caption');

  static String? groupName(String? value) => _atLeast(value, 3, 'Enter a group name');

  static String? _atLeast(String? value, int min, String emptyMessage) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return emptyMessage;
    return text.length < min ? 'Use at least $min characters' : null;
  }
}
