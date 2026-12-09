import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ggt_assignment/core/supabase.dart';

class AuthProvider with ChangeNotifier {
  late final StreamSubscription<AuthState> _sub;
  User? _user = db.auth.currentUser;

  AuthProvider() {
    _sub = db.auth.onAuthStateChange.listen((state) {
      _user = state.session?.user;
      notifyListeners();
    });
  }

  User? get user => _user;
  String? get email => _user?.email;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
