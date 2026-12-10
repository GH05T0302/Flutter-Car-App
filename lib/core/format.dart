import 'package:intl/intl.dart';

enum DueState { overdue, soon, later }

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole days from today until [due] (negative when past).
int daysUntil(DateTime due, {DateTime? now}) =>
    _day(due).difference(_day(now ?? DateTime.now())).inDays;

DueState dueState(DateTime due, {DateTime? now}) {
  final d = daysUntil(due, now: now);
  if (d < 0) return DueState.overdue;
  if (d <= 7) return DueState.soon;
  return DueState.later;
}

String relativeDue(DateTime due, {DateTime? now}) {
  final d = daysUntil(due, now: now);
  if (d == 0) return 'Due today';
  if (d == 1) return 'Tomorrow';
  if (d == -1) return '1 day overdue';
  if (d < 0) return '${-d} days overdue';
  if (d < 60) return 'In $d days';
  final months = (d / 30).round();
  return 'In $months months';
}

String longDate(DateTime d) => DateFormat('d MMM yyyy').format(d);
String dayNumber(DateTime d) => DateFormat('d').format(d);
String monthShort(DateTime d) => DateFormat('MMM').format(d).toUpperCase();
String km(int value) => '${NumberFormat.decimalPattern().format(value)} km';
