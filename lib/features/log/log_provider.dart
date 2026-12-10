import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/log/log_repository.dart';

class LogProvider with ChangeNotifier {
  final LogRepository _repo;
  StreamSubscription<List<LogEntry>>? _sub;
  String? _boundUid;
  List<LogEntry> _entries = [];

  LogProvider(this._repo);

  /// Re-subscribes whenever the signed-in user changes (called from main.dart).
  void bind(String? uid) {
    if (uid == _boundUid) return;
    _boundUid = uid;
    _sub?.cancel();
    _entries = [];
    if (uid == null) return;
    _sub = _repo.watch().listen((e) {
      _entries = e;
      notifyListeners();
    }, onError: (e) => debugPrint('Log stream error: $e'));
  }

  List<LogEntry> get entries => _entries;

  Future<LogEntry> add(LogEntry e) => _repo.add(e);
  Future<void> update(LogEntry e) => _repo.update(e);
  Future<void> remove(String id) => _repo.remove(id);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
