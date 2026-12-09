import 'package:ggt_assignment/core/supabase.dart';

class MaintenanceTask {
  final String? id;
  final String task;
  final String vehicleId;
  final String vehicleName; // denormalised for display only
  final int mileage;
  final DateTime dueDate;
  final bool isCompleted;

  const MaintenanceTask({
    this.id,
    required this.task,
    required this.vehicleId,
    required this.vehicleName,
    required this.mileage,
    required this.dueDate,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() => {
        'task': task,
        'vehicle_id': vehicleId,
        'vehicle_name': vehicleName,
        'mileage': mileage,
        'due_date': writeDate(dueDate),
        'is_completed': isCompleted,
      };

  factory MaintenanceTask.fromMap(Map<String, dynamic> m, String id) => MaintenanceTask(
        id: id,
        task: m['task'],
        vehicleId: m['vehicle_id'],
        vehicleName: m['vehicle_name'] ?? '',
        mileage: m['mileage'],
        dueDate: readDate(m['due_date']),
        isCompleted: m['is_completed'] ?? false,
      );
}
