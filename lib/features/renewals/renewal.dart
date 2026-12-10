import 'dart:math';
import 'package:intl/intl.dart';

/// Anything with an expiry date. No car = a personal renewal (licence...).
/// No [everyMonths] = it doesn't repeat. [billId] is the repeating Log bill it keeps priced.
class Renewal {
  final String? id;
  final String? vehicleId;
  final String title;
  final DateTime dueDate;
  final int? everyMonths;
  final String? documentPath;
  final String? billId;
  final String? note;

  const Renewal({
    this.id,
    this.vehicleId,
    required this.title,
    required this.dueDate,
    this.everyMonths,
    this.documentPath,
    this.billId,
    this.note,
  });

  bool get repeats => everyMonths != null;

  Map<String, dynamic> toMap() => {
        'vehicle_id': vehicleId,
        'title': title.trim(),
        'due_date': DateFormat('yyyy-MM-dd').format(dueDate),
        'every_months': everyMonths,
        'document_path': documentPath,
        'bill_id': billId,
        'note': (note?.trim().isEmpty ?? true) ? null : note!.trim(),
      };

  factory Renewal.fromMap(Map<String, dynamic> m) => Renewal(
        id: m['id'],
        vehicleId: m['vehicle_id'],
        title: m['title'],
        dueDate: DateTime.parse(m['due_date']),
        everyMonths: m['every_months'],
        documentPath: m['document_path'],
        billId: m['bill_id'],
        note: m['note'],
      );

  Renewal copyWith({String? id, DateTime? dueDate, String? documentPath, String? billId}) => Renewal(
        id: id ?? this.id,
        vehicleId: vehicleId,
        title: title,
        dueDate: dueDate ?? this.dueDate,
        everyMonths: everyMonths,
        documentPath: documentPath ?? this.documentPath,
        billId: billId ?? this.billId,
        note: note,
      );
}

/// The same day [months] later, on the month's last day if that month is shorter.
DateTime nextDue(DateTime due, int months) {
  final y = due.year + (due.month - 1 + months) ~/ 12;
  final m = (due.month - 1 + months) % 12 + 1;
  return DateTime(y, m, min(due.day, DateTime(y, m + 1, 0).day));
}

/// Names offered in the form, with how often each usually repeats (null = doesn't).
List<({String title, int? everyMonths})> renewalSuggestions(String? countryCode) {
  final us = countryCode == 'US';
  return [
    (title: us ? 'Inspection' : 'MOT', everyMonths: 12),
    (title: 'Insurance', everyMonths: 12),
    (title: us ? 'Registration' : 'Road tax', everyMonths: 12),
    (title: 'Driving licence', everyMonths: 120),
    (title: 'Breakdown cover', everyMonths: 12),
    (title: 'Warranty', everyMonths: null),
    (title: 'Parking permit', everyMonths: 12),
  ];
}
