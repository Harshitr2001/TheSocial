import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// A message a user can act on, for any error the app shows.
String errorText(Object error) {
  if (error is GoogleSignInException) return 'Google sign-in did not work. Try again.';
  if (error is! FirebaseException) return 'Something went wrong. Try again.';
  return switch (error.code) {
    // One message for both, so the form does not reveal which emails have an account.
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' ||
    'invalid-login-credentials' => 'The email or password is wrong.',
    'invalid-email' => 'Enter a valid email address.',
    'email-already-in-use' => 'This email already has an account. Log in instead.',
    'weak-password' => 'Choose a stronger password.',
    'user-disabled' => 'This account has been disabled.',
    'too-many-requests' => 'Too many attempts. Wait a few minutes and try again.',
    'network-request-failed' ||
    'unavailable' ||
    'retry-limit-exceeded' => 'No connection. Check your internet and try again.',
    'permission-denied' || 'unauthorized' => 'You do not have access to this.',
    _ => 'Something went wrong. Try again.',
  };
}
