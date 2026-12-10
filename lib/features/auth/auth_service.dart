import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/core/toast.dart';

class AuthService {
  Future<User?> signUpWithEmailAndPassword(String email, String password) async {
    try {
      final res = await db.auth.signUp(email: email, password: password);
      return res.user;
    } on AuthException catch (e) {
      showToast(message: friendlyAuthError(e));
    }
    return null;
  }

  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final res = await db.auth.signInWithPassword(email: email, password: password);
      return res.user;
    } on AuthException catch (e) {
      showToast(message: friendlyAuthError(e));
    }
    return null;
  }

  Future<void> signOut({bool quiet = false}) async {
    try {
      await db.auth.signOut();
      if (!quiet) showToast(message: 'Signed out');
    } catch (e) {
      showToast(message: 'An error occurred while signing out: $e');
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await db.auth.resetPasswordForEmail(email);
      showToast(message: 'Password reset email sent.');
    } on AuthException catch (e) {
      showToast(message: friendlyAuthError(e));
    }
  }
}

/// Turns Supabase auth errors into plain words; falls back to its own message.
String friendlyAuthError(AuthException e) {
  final m = e.message.toLowerCase();
  if (m.contains('invalid login')) return "That email and password don't match.";
  if (m.contains('already registered')) return 'There is already an account with that email. Sign in instead.';
  if (m.contains('email not confirmed')) return 'Check your inbox and confirm your email first.';
  return e.message;
}
