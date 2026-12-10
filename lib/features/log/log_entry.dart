import 'package:intl/intl.dart';
import 'package:ggt_assignment/core/supabase.dart';

enum LogKind { fuel, charge, bill }

enum Repeat { month, year }

const billCategories = [
  'Insurance', 'Road tax', 'Finance', 'Repairs', 'Parts', 'Parking and tolls', 'Cleaning', 'Other',
];

/// A fill-up, a charge or a bill. Quantity is litres (fuel) or kWh (charge); odometer is km.
/// A repeating bill is one row: the app counts its occurrences.
class LogEntry {
  final String? id;
  final String vehicleId;
  final LogKind kind;
  final DateTime date;
  final double amount;
  final double? quantity;
  final int? odometer;
  final bool fullTank;
  final String? category;
  final String? note;
  final String? receiptPath;
  final Repeat? repeatEvery;
  final DateTime? repeatUntil;

  const LogEntry({
    this.id,
    required this.vehicleId,
    required this.kind,
    required this.date,
    required this.amount,
    this.quantity,
    this.odometer,
    this.fullTank = false,
    this.category,
    this.note,
    this.receiptPath,
    this.repeatEvery,
    this.repeatUntil,
  });

  Map<String, dynamic> toMap() => {
        'vehicle_id': vehicleId,
        'kind': kind.name,
        'date': writeDate(date),
        'amount': amount,
        'quantity': quantity,
        'odometer': odometer,
        'full_tank': fullTank,
        'category': category,
        'note': (note?.trim().isEmpty ?? true) ? null : note!.trim(),
        'receipt_path': receiptPath,
        'repeat_every': repeatEvery?.name,
        'repeat_until': repeatUntil == null ? null : DateFormat('yyyy-MM-dd').format(repeatUntil!),
      };

  factory LogEntry.fromMap(Map<String, dynamic> m) => LogEntry(
        id: m['id'],
        vehicleId: m['vehicle_id'],
        kind: LogKind.values.byName(m['kind']),
        date: readDate(m['date']),
        amount: (m['amount'] as num).toDouble(),
        quantity: (m['quantity'] as num?)?.toDouble(),
        odometer: m['odometer'],
        fullTank: m['full_tank'] ?? false,
        category: m['category'],
        note: m['note'],
        receiptPath: m['receipt_path'],
        repeatEvery: m['repeat_every'] == null ? null : Repeat.values.byName(m['repeat_every']),
        repeatUntil: m['repeat_until'] == null ? null : DateTime.parse(m['repeat_until']),
      );

  LogEntry copyWith({String? id, DateTime? repeatUntil, String? receiptPath, double? amount}) => LogEntry(
        id: id ?? this.id,
        vehicleId: vehicleId,
        kind: kind,
        date: date,
        amount: amount ?? this.amount,
        quantity: quantity,
        odometer: odometer,
        fullTank: fullTank,
        category: category,
        note: note,
        receiptPath: receiptPath ?? this.receiptPath,
        repeatEvery: repeatEvery,
        repeatUntil: repeatUntil ?? this.repeatUntil,
      );
}
