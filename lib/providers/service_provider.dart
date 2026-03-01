import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/service_log.dart';

class ServiceProvider with ChangeNotifier {
  final String userEmail;
  StreamSubscription<QuerySnapshot>? _subscription;

  ServiceProvider(this.userEmail) {
    fetchServiceLogs();
  }

  List<ServiceLog> _serviceLogs = [];
  List<ServiceLog> get serviceLogs => _serviceLogs;

  Future<void> fetchServiceLogs() async {
    try {
      _subscription?.cancel();
      _subscription = FirebaseFirestore.instance
          .collection('serviceLogs')
          .doc(userEmail)
          .collection('logs')
          .snapshots()
          .listen((querySnapshot) {
            
        _serviceLogs = querySnapshot.docs.map((doc) {
          final data = doc.data();
          return ServiceLog.fromMap(data);
        }).toList();

        notifyListeners();
      });
    } catch (error) {
      debugPrint('Error fetching service logs: $error');
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> addServiceLog(ServiceLog serviceLog) async {
    try {
      await FirebaseFirestore.instance
          .collection('serviceLogs')
          .doc(userEmail)
          .collection('logs')
          .add(serviceLog.toMap());

      debugPrint('Service log added successfully');
    } catch (error) {
      debugPrint('Error adding service log: $error');
    }
  }
}
