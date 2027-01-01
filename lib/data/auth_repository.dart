import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// The signed-in login. The public profile is an `AppUser` in Firestore.
class Account {
  const Account({required this.uid, this.email, this.displayName, this.photoUrl});

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
}

class AuthRepository {
  AuthRepository(this._auth, this._google, {this.googleWebClientId, this.googleIosClientId});

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  final String? googleWebClientId;
  final String? googleIosClientId;

  Future<void>? _googleReady;

  Stream<Account?> get accountChanges => _auth.authStateChanges().map(_toAccount);

  bool get isSignedIn => _auth.currentUser != null;

  /// Signs out a stored login that no longer exists on the server.
  Future<void> dropStaleLogin() async {
    try {
      await _auth.currentUser?.reload().timeout(const Duration(seconds: 5));
    } on FirebaseAuthException catch (error) {
      const gone = {'user-not-found', 'user-disabled', 'user-token-expired', 'invalid-user-token'};
      if (gone.contains(error.code)) await _auth.signOut();
    } on Exception {
      // Offline: keep the login and let the app work from its cache.
    }
  }

  Future<Account> register(String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    return _toAccount(result.user)!;
  }

  Future<void> logIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> logInWithGoogle() async {
    await _startGoogle();
    final GoogleSignInAccount account;
    try {
      account = await _google.authenticate();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return;
      rethrow;
    }
    final credential = GoogleAuthProvider.credential(idToken: account.authentication.idToken);
    await _auth.signInWithCredential(credential);
  }

  Future<void> logOut() async {
    if (_googleReady != null) await _google.signOut();
    await _auth.signOut();
  }

  Future<void> _startGoogle() => _googleReady ??= _google.initialize(
    clientId: googleIosClientId,
    serverClientId: googleWebClientId,
  );

  static Account? _toAccount(User? user) => user == null
      ? null
      : Account(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          photoUrl: user.photoURL,
        );
}
