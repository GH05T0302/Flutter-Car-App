import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/vehicle.dart';

class VehicleProvider with ChangeNotifier {
  final String userEmail;
  StreamSubscription<QuerySnapshot>? _subscription;

  VehicleProvider(this.userEmail);

  List<Vehicle> _vehicles = [];
  List<Vehicle> get vehicles => _vehicles;

  Future<void> fetchVehicles() async {
    try {
      _subscription?.cancel();
      _subscription = FirebaseFirestore.instance
          .collection('vehicles')
          .doc(userEmail)
          .collection('userVehicles')
          .snapshots()
          .listen((querySnapshot) {
        
        _vehicles = querySnapshot.docs.map((doc) {
          final data = doc.data();
          return Vehicle.fromMap(data, doc.id);
        }).toList();

        notifyListeners(); // Notify listeners of data changes
      });
    } catch (error) {
      debugPrint('Error fetching vehicles: $error');
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> addVehicle(Vehicle vehicle) async {
    try {
      debugPrint('Adding vehicle: ${vehicle.toMap()}');
      
      await FirebaseFirestore.instance
          .collection('vehicles')
          .doc(userEmail)
          .collection('userVehicles')
          .add(vehicle.toMap());
          
      // With Stream, local manual add and notifyListeners() are no longer necessary.
      debugPrint('Vehicle added successfully');
    } catch (error) {
      debugPrint('Error adding vehicle: $error');
    }
  }


  Future<void> updateVehicle(Vehicle oldVehicle, Vehicle newVehicle) async {
    try {
      if (oldVehicle.id == null) {
        debugPrint('Error: Attempted to update a vehicle without an ID');
        return;
      }
      
      newVehicle.id = oldVehicle.id; // Ensure the new object retains the same ID
      final vehicleMap = newVehicle.toMap();
      debugPrint('Updating document ${oldVehicle.id} with data: $vehicleMap');

      await FirebaseFirestore.instance
          .collection('vehicles')
          .doc(userEmail)
          .collection('userVehicles')
          .doc(oldVehicle.id)
          .update(vehicleMap);

      debugPrint('Vehicle updated successfully');
    } catch (error) {
      debugPrint('Error updating vehicle: $error');
    }
  }

  Future<void> removeVehicle(Vehicle vehicle) async {
    try {
      if (vehicle.id == null) {
        debugPrint('Error: Attempted to remove a vehicle without an ID');
        return;
      }
      
      await FirebaseFirestore.instance
          .collection('vehicles')
          .doc(userEmail)
          .collection('userVehicles')
          .doc(vehicle.id)
          .delete();
          
      debugPrint('Vehicle removed successfully');
    } catch (error) {
      debugPrint('Error removing vehicle: $error');
    }
  }

  Future<void> debugFetchVehicles() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('vehicles')
          .doc(userEmail)
          .collection('userVehicles')
          .get();

      debugPrint('Total documents found: ${querySnapshot.docs.length}');
      for (var doc in querySnapshot.docs) {
        debugPrint('Document ID: ${doc.id}, Data: ${doc.data()}');
      }
    } catch (error) {
      debugPrint('Error fetching vehicles: $error');
    }
  }
}
