import 'package:ggt_assignment/core/supabase.dart';

class ServiceLog {
  final String? id;
  final String task;
  final String vehicleId;
  final String vehicleName;
  final int mileage;
  final DateTime dueDate;
  final DateTime completedDate;

  const ServiceLog({
    this.id,
    required this.task,
    required this.vehicleId,
    required this.vehicleName,
    required this.mileage,
    required this.dueDate,
    required this.completedDate,
  });

  Map<String, dynamic> toMap() => {
        'task': task,
        'vehicle_id': vehicleId,
        'vehicle_name': vehicleName,
        'mileage': mileage,
        'due_date': writeDate(dueDate),
        'completed_date': writeDate(completedDate),
      };

  factory ServiceLog.fromMap(Map<String, dynamic> m, String id) => ServiceLog(
        id: id,
        task: m['task'],
        vehicleId: m['vehicle_id'],
        vehicleName: m['vehicle_name'] ?? '',
        mileage: m['mileage'],
        dueDate: readDate(m['due_date']),
        completedDate: readDate(m['completed_date']),
      );
}
