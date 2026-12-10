import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/log/log_repository.dart';
import 'package:ggt_assignment/features/log/receipt_store.dart';

class LogProvider with ChangeNotifier {
  final LogRepository _repo;
  final ReceiptStore receipts;
  StreamSubscription<List<LogEntry>>? _sub;
  String? _boundUid;
  List<LogEntry> _entries = [];
  final _held = <String>{}; // swiped away, waiting out the Undo window

  /// Told when a price change moves a bill to a new row, so anything priced from the old row
  /// (a renewal) can follow it. main.dart connects it; the Log doesn't know who listens.
  Future<void> Function(String oldId, String newId)? onBillReplaced;

  LogProvider(this._repo, [ReceiptStore? receipts]) : receipts = receipts ?? ReceiptStore();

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

  List<LogEntry> get entries => _entries.where((e) => !_held.contains(e.id)).toList();

  void hold(String id, bool held) {
    held ? _held.add(id) : _held.remove(id);
    notifyListeners();
  }

  Future<LogEntry> add(LogEntry e) => _repo.add(e);
  Future<void> update(LogEntry e) => _repo.update(e);
  /// Deletes the entry, then its receipt photo (best effort: a stray photo is harmless).
  Future<void> remove(String id) async {
    final photo = _entries.where((e) => e.id == id).firstOrNull?.receiptPath;
    await _repo.remove(id);
    if (photo == null) return;
    try {
      await receipts.delete(photo);
    } catch (e) {
      debugPrint('Receipt delete failed: $e');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
