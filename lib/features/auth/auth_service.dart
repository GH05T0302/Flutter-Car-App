import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/core/toast.dart';

class AuthService {
  Future<User?> signUpWithEmailAndPassword(String email, String password) async {
    try {
      final res = await db.auth.signUp(email: email, password: password);
      return res.user;
    } on AuthException catch (e) {
      showToast(message: e.message);
    }
    return null;
  }

  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final res = await db.auth.signInWithPassword(email: email, password: password);
      return res.user;
    } on AuthException catch (e) {
      showToast(message: e.message);
    }
    return null;
  }

  Future<void> signOut() async {
    try {
      await db.auth.signOut();
      showToast(message: 'Successfully signed out.');
    } catch (e) {
      showToast(message: 'An error occurred while signing out: $e');
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await db.auth.resetPasswordForEmail(email);
      showToast(message: 'Password reset email sent.');
    } on AuthException catch (e) {
      showToast(message: e.message);
    }
  }
}
