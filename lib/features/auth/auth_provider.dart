import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ggt_assignment/core/supabase.dart';

class AuthProvider with ChangeNotifier {
  StreamSubscription<AuthState>? _sub;
  User? _user;

  AuthProvider() {
    _user = db.auth.currentUser;
    _sub = db.auth.onAuthStateChange.listen((state) {
      _user = state.session?.user;
      notifyListeners();
    });
  }

  /// No backend; for widget tests, which override [email].
  @visibleForTesting
  AuthProvider.forTest();

  User? get user => _user;
  String? get email => _user?.email;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
