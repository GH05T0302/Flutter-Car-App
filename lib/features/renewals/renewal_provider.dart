import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ggt_assignment/features/log/receipt_store.dart';
import 'package:ggt_assignment/features/renewals/renewal.dart';
import 'package:ggt_assignment/features/renewals/renewal_repository.dart';

class RenewalProvider with ChangeNotifier {
  final RenewalRepository _repo;
  final ReceiptStore documents;
  StreamSubscription<List<Renewal>>? _sub;
  String? _boundUid;
  List<Renewal> _renewals = [];

  RenewalProvider(this._repo, [ReceiptStore? documents]) : documents = documents ?? ReceiptStore('documents');

  /// Re-subscribes whenever the signed-in user changes (called from main.dart).
  void bind(String? uid) {
    if (uid == _boundUid) return;
    _boundUid = uid;
    _sub?.cancel();
    _renewals = [];
    notifyListeners();
    if (uid == null) return;
    _sub = _repo.watch().listen((r) {
      _renewals = r;
      notifyListeners();
    }, onError: (e) => debugPrint('Renewals stream error: $e'));
  }

  List<Renewal> get renewals => _renewals;

  Future<Renewal> add(Renewal r) => _repo.add(r);
  Future<void> update(Renewal r) => _repo.update(r);
  Future<void> relinkBill(String oldBillId, String newBillId) => _repo.relinkBill(oldBillId, newBillId);

  /// Deletes the renewal, then its photo (best effort: a stray photo is harmless).
  Future<void> remove(String id) async {
    final photo = _renewals.where((r) => r.id == id).firstOrNull?.documentPath;
    await _repo.remove(id);
    if (photo == null) return;
    try {
      await documents.delete(photo);
    } catch (e) {
      debugPrint('Document delete failed: $e');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
