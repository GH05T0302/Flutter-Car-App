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

  /// True when signing up or in left a live session (email confirmation off).
  bool get hasSession => db.auth.currentSession != null;

  /// Checks [oldPassword] by signing in again (Supabase has no reauthenticate call), then sets [newPassword].
  /// Shows what went wrong and returns false on failure.
  Future<bool> changePassword(String oldPassword, String newPassword) async {
    try {
      final email = db.auth.currentUser?.email ?? '';
      await db.auth.signInWithPassword(email: email, password: oldPassword);
      await db.auth.updateUser(UserAttributes(password: newPassword));
      return true;
    } on AuthException catch (e) {
      showToast(message: friendlyAuthError(e));
    } catch (_) {
      showToast(message: "Couldn't change your password. Check your connection and try again.");
    }
    return false;
  }

  /// Deletes the signed-in user and, through the database's cascades, all their rows. Throws on failure.
  Future<void> deleteAccount() => db.rpc('delete_user');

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
