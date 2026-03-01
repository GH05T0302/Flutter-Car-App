import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/maintenance_task.dart';
import 'package:ggt_assignment/providers/service_provider.dart';
import 'package:ggt_assignment/model/service_log.dart';

class MaintenanceProvider with ChangeNotifier {
  final String userEmail;
  final ServiceProvider serviceProvider;
  StreamSubscription<QuerySnapshot>? _subscription;

  MaintenanceProvider(this.userEmail, this.serviceProvider) {
    fetchTasks();
  }

  List<MaintenanceTask> _tasks = [];
  List<MaintenanceTask> get tasks => _tasks;

  Future<void> fetchTasks() async {
    try {
      _subscription?.cancel();
      _subscription = FirebaseFirestore.instance
          .collection('maintenance')
          .doc(userEmail)
          .collection('userTasks')
          .snapshots()
          .listen((querySnapshot) {
            
        _tasks = querySnapshot.docs.map((doc) {
          final data = doc.data();
          return MaintenanceTask.fromMap(data);
        }).toList();

        notifyListeners();
      });
    } catch (error) {
      debugPrint('Error fetching tasks: $error');
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> addTask(MaintenanceTask task) async {
    try {
      await FirebaseFirestore.instance
          .collection('maintenance')
          .doc(userEmail)
          .collection('userTasks')
          .add(task.toMap());

      debugPrint('Task added successfully');
    } catch (error) {
      debugPrint('Error adding task: $error');
    }
  }

  Future<void> updateTask(MaintenanceTask oldTask, MaintenanceTask newTask) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('maintenance')
          .doc(userEmail)
          .collection('userTasks')
          .where('taskID', isEqualTo: oldTask.taskID)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs[0].id;

        await FirebaseFirestore.instance
            .collection('maintenance')
            .doc(userEmail)
            .collection('userTasks')
            .doc(docId)
            .update(newTask.toMap());

        debugPrint('Task updated successfully');
      } else {
        debugPrint('No matching document found to update');
      }
    } catch (error) {
      debugPrint('Error updating task: $error');
    }
  }

  Future<void> completeTask(MaintenanceTask task) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('maintenance')
          .doc(userEmail)
          .collection('userTasks')
          .where('taskID', isEqualTo: task.taskID)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs[0].id;

        // Add to service log
        final serviceLog = ServiceLog(
          task: task.task,
          taskID: task.taskID,
          mileage: task.mileage,
          dueDate: task.dueDate,
          vehicle: task.vehicle,
          completedDate: DateTime.now(),
        );
        await serviceProvider.addServiceLog(serviceLog);

        // Remove from maintenance tasks
        await FirebaseFirestore.instance
            .collection('maintenance')
            .doc(userEmail)
            .collection('userTasks')
            .doc(docId)
            .delete();

        debugPrint('Task marked as completed and moved to service log');
      } else {
        debugPrint('No matching document found to update');
      }
    } catch (error) {
      debugPrint('Error completing task: $error');
    }
  }

  Future<void> removeTask(String taskID) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('maintenance')
          .doc(userEmail)
          .collection('userTasks')
          .where('taskID', isEqualTo: taskID)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs[0].id;
        await FirebaseFirestore.instance
            .collection('maintenance')
            .doc(userEmail)
            .collection('userTasks')
            .doc(docId)
            .delete();

        debugPrint('Task removed successfully');
      }
    } catch (error) {
      debugPrint('Error removing task: $error');
    }
  }
}
