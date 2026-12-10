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

enum Units { km, miles }

/// Display preferences, set by SettingsProvider. shortcut: process-wide statics
/// rather than threading context through every formatter; fine for one user per app.
class Fmt {
  static Units units = Units.km;
  static String datePattern = 'd MMM yyyy';
  static bool reminders = true;
  static int leadDays = 7;
}

/// What the app promises about reminders, following the Settings.
String reminderNote() {
  if (!Fmt.reminders) return 'Reminders are off in Settings.';
  final lead = switch (Fmt.leadDays) { 1 => 'a day', 7 => 'a week', 14 => '2 weeks', final d => '$d days' };
  return "I'll remind you $lead before it's due.";
}

const _kmPerMile = 1.609344;

String get unitLabel => Fmt.units == Units.km ? 'km' : 'mi';

/// Stored km -> the number shown in the user's unit.
int toDisplay(int km) => Fmt.units == Units.km ? km : (km / _kmPerMile).round();

/// A number typed in the user's unit -> km for storage.
int fromDisplay(int value) => Fmt.units == Units.km ? value : (value * _kmPerMile).round();

String longDate(DateTime d) => DateFormat(Fmt.datePattern).format(d);
String dayNumber(DateTime d) => DateFormat('d').format(d);
String monthShort(DateTime d) => DateFormat('MMM').format(d).toUpperCase();
/// A stored km value, formatted in the user's unit: "85,000 km" / "52,817 mi".
String distance(int km) => '${NumberFormat.decimalPattern().format(toDisplay(km))} $unitLabel';
