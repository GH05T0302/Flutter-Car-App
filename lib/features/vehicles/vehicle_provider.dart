import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ggt_assignment/features/vehicles/vehicle.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_repository.dart';

class VehicleProvider with ChangeNotifier {
  final VehicleRepository _repo;
  late final StreamSubscription<List<Vehicle>> _sub;
  List<Vehicle> _vehicles = [];

  VehicleProvider(this._repo) {
    _sub = _repo.watch().listen((v) {
      _vehicles = v;
      notifyListeners();
    }, onError: (e) => debugPrint('Vehicle stream error: $e'));
  }

  List<Vehicle> get vehicles => _vehicles;

  Future<void> addVehicle(Vehicle v) => _repo.add(v);
  Future<void> updateVehicle(Vehicle v) => _repo.update(v);
  Future<void> removeVehicle(Vehicle v) => _repo.remove(v.id!);

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
