import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_repository.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';

class MaintenanceProvider with ChangeNotifier {
  final MaintenanceRepository _repo;
  StreamSubscription<List<MaintenanceTask>>? _sub;
  String? _boundUid;
  List<MaintenanceTask> _tasks = [];

  MaintenanceProvider(this._repo);

  /// Re-subscribes whenever the signed-in user changes (called from main.dart).
  void bind(String? uid) {
    if (uid == _boundUid) return;
    _boundUid = uid;
    _sub?.cancel();
    _tasks = [];
    if (uid == null) return;
    _sub = _repo.watch().listen((t) {
      _tasks = t;
      notifyListeners();
    }, onError: (e) => debugPrint('Task stream error: $e'));
  }

  List<MaintenanceTask> get tasks => _tasks;

  Future<void> addTask(MaintenanceTask t) => _repo.add(t);
  Future<void> updateTask(MaintenanceTask t) => _repo.update(t);
  Future<void> completeTask(MaintenanceTask t) => _repo.complete(t);
  Future<void> snoozeTask(MaintenanceTask t, Duration by) => _repo.snooze(t, by);
  Future<void> removeTask(String id) => _repo.remove(id);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
