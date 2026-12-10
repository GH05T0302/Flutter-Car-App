import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ggt_assignment/features/service_history/service_log.dart';
import 'package:ggt_assignment/features/service_history/service_repository.dart';

class ServiceProvider with ChangeNotifier {
  final ServiceRepository _repo;
  StreamSubscription<List<ServiceLog>>? _sub;
  String? _boundUid;
  List<ServiceLog> _logs = [];

  ServiceProvider(this._repo);

  /// Re-subscribes whenever the signed-in user changes (called from main.dart).
  void bind(String? uid) {
    if (uid == _boundUid) return;
    _boundUid = uid;
    _sub?.cancel();
    _logs = [];
    if (uid == null) return;
    _sub = _repo.watch().listen((l) {
      _logs = l;
      notifyListeners();
    }, onError: (e) => debugPrint('Service log stream error: $e'));
  }

  List<ServiceLog> get serviceLogs => _logs;

  Future<void> setCost(String id, double? cost) => _repo.setCost(id, cost);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
