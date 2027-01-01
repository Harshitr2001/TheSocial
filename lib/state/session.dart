import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../data/image_repository.dart';
import '../data/user_repository.dart';
import '../models/app_user.dart';

enum SessionStatus { loading, signedOut, signedIn, failed }

/// Who is signed in. Firebase keeps the login itself; no password is stored by the app.
class Session extends ChangeNotifier {
  Session(this._auth, this._users, this._images) {
    unawaited(_start());
  }

  final AuthRepository _auth;
  final UserRepository _users;
  final ImageRepository _images;

  StreamSubscription<Account?>? _accountChanges;
  SessionStatus _status = SessionStatus.loading;
  Account? _account;
  AppUser? _me;
  Object? _error;
  bool _isSigningUp = false;
  bool _isDisposed = false;

  SessionStatus get status => _status;
  Object? get error => _error;
  String? get email => _account?.email;

  /// The signed-in user. Only screens behind the sign-in may read it.
  AppUser get me => _me!;

  Future<void> logIn(String email, String password) => _auth.logIn(email, password);

  Future<void> logInWithGoogle() => _auth.logInWithGoogle();

  Future<void> logOut() => _auth.logOut();

  /// Creates the login and its profile. Returns false when only the photo could not be saved.
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    File? photo,
  }) async {
    _isSigningUp = true;
    try {
      _account = await _auth.register(email, password);
      final uid = _account!.uid;
      String? imageUrl;
      var photoSaved = true;
      if (photo != null) {
        try {
          imageUrl = (await _images.uploadAvatar(uid, photo)).url;
        } on Exception catch (error) {
          debugPrint('Profile photo upload failed: $error');
          photoSaved = false;
        }
      }
      final user = AppUser(uid: uid, name: name, imageUrl: imageUrl);
      await _users.create(user);
      _update(SessionStatus.signedIn, me: user);
      return photoSaved;
    } catch (_) {
      // Without a profile the login is of no use yet. Logging in later creates one.
      if (_auth.isSignedIn) await _auth.logOut();
      rethrow;
    } finally {
      _isSigningUp = false;
    }
  }

  /// Loads the profile again after [SessionStatus.failed].
  Future<void> retry() async {
    final account = _account;
    if (account == null) return;
    _update(SessionStatus.loading);
    await _openProfile(account);
  }

  Future<void> _start() async {
    await _auth.dropStaleLogin();
    if (_isDisposed) return;
    _accountChanges = _auth.accountChanges.listen(_onAccount);
  }

  Future<void> _onAccount(Account? account) async {
    _account = account;
    if (account == null) {
      _update(SessionStatus.signedOut);
    } else if (!_isSigningUp) {
      await _openProfile(account);
    }
  }

  /// A Google login, or a sign-up that was cut short, has no profile yet and gets one here.
  Future<void> _openProfile(Account account) async {
    try {
      var user = await _users.find(account.uid);
      if (user == null) {
        user = profileFor(account);
        await _users.create(user);
      }
      if (_account?.uid == account.uid) _update(SessionStatus.signedIn, me: user);
    } on Exception catch (error) {
      if (_account?.uid == account.uid) _update(SessionStatus.failed, error: error);
    }
  }

  void _update(SessionStatus status, {AppUser? me, Object? error}) {
    if (_isDisposed) return;
    _status = status;
    _me = me;
    _error = error;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _accountChanges?.cancel();
    super.dispose();
  }
}

@visibleForTesting
AppUser profileFor(Account account) {
  final fallback = account.email?.split('@').first ?? '';
  final source = (account.displayName?.trim().isNotEmpty ?? false)
      ? account.displayName!.trim()
      : fallback;
  final name = source.length > 30 ? source.substring(0, 30).trim() : source;
  final photo = Uri.tryParse(account.photoUrl ?? '');
  final isGooglePhoto = photo != null && photo.host.endsWith('.googleusercontent.com');
  return AppUser(
    uid: account.uid,
    name: name.length < 2 ? 'New user' : name,
    imageUrl: isGooglePhoto ? account.photoUrl : null,
  );
}
