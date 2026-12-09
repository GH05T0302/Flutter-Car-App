import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ggt_assignment/features/service_history/service_log.dart';
import 'package:ggt_assignment/features/service_history/service_repository.dart';

class ServiceProvider with ChangeNotifier {
  late final StreamSubscription<List<ServiceLog>> _sub;
  List<ServiceLog> _logs = [];

  ServiceProvider(ServiceRepository repo) {
    _sub = repo.watch().listen((l) {
      _logs = l;
      notifyListeners();
    }, onError: (e) => debugPrint('Service log stream error: $e'));
  }

  List<ServiceLog> get serviceLogs => _logs;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
