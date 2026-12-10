// Totals, economy and averages for the Log. Pure: callers pass the clock.
import 'dart:math';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/service_history/service_log.dart';

int _lastDay(int year, int month) => DateTime(year, month + 1, 0).day;

/// The [k]th occurrence of a repeating entry, anchored on the original day
/// (a bill on the 31st is on the 30th in April and back on the 31st in May).
DateTime _nth(LogEntry e, int k) {
  final d = e.date;
  final months = e.repeatEvery == Repeat.year ? 12 * k : k;
  final y = d.year + (d.month - 1 + months) ~/ 12;
  final m = (d.month - 1 + months) % 12 + 1;
  return DateTime(y, m, min(d.day, _lastDay(y, m)), d.hour, d.minute, d.second);
}

bool _beforeEnd(LogEntry e, DateTime d) {
  final u = e.repeatUntil;
  return u == null || d.isBefore(DateTime(u.year, u.month, u.day + 1));
}

/// When [e] happens inside [from, to). Callers clamp [to] to tomorrow so future
/// payments of a repeating bill aren't counted yet.
List<DateTime> occurrences(LogEntry e, DateTime from, DateTime to) {
  final out = <DateTime>[];
  if (e.repeatEvery == null) {
    if (!e.date.isBefore(from) && e.date.isBefore(to)) out.add(e.date);
    return out;
  }
  for (var k = 0;; k++) {
    final d = _nth(e, k);
    if (!d.isBefore(to) || !_beforeEnd(e, d)) break;
    if (!d.isBefore(from)) out.add(d);
  }
  return out;
}

/// The first payment of a repeating entry after [now] (the entry's own date if that's later).
DateTime nextOccurrence(LogEntry e, DateTime now) {
  for (var k = 0;; k++) {
    final d = _nth(e, k);
    if (d.isAfter(now)) return d;
  }
}

/// Spend in [from, to): entries (each occurrence) plus service costs, for one car or all.
double totalFor({
  required List<LogEntry> entries,
  required List<ServiceLog> services,
  String? vehicleId,
  required DateTime from,
  required DateTime to,
}) {
  var sum = 0.0;
  for (final e in entries) {
    if (vehicleId != null && e.vehicleId != vehicleId) continue;
    sum += occurrences(e, from, to).length * e.amount;
  }
  for (final s in services) {
    if (vehicleId != null && s.vehicleId != vehicleId) continue;
    if (s.cost != null && !s.completedDate.isBefore(from) && s.completedDate.isBefore(to)) sum += s.cost!;
  }
  return sum;
}

List<LogEntry> _withOdometer(List<LogEntry> list) =>
    list.where((e) => e.odometer != null).toList()..sort((a, b) => a.odometer!.compareTo(b.odometer!));

/// Litres per km over every full-to-full span: litres added after one full fill,
/// up to and including the next, over the km between them. Null until two full fills.
double? fuelEconomyKm(List<LogEntry> fuel) {
  final fills = _withOdometer(fuel);
  var litres = 0.0, km = 0, pending = 0.0;
  LogEntry? lastFull;
  for (final f in fills) {
    pending += f.quantity ?? 0;
    if (!f.fullTank) continue;
    if (lastFull != null) {
      litres += pending;
      km += f.odometer! - lastFull.odometer!;
    }
    lastFull = f;
    pending = 0;
  }
  return km > 0 ? litres / km : null;
}

/// kWh per km between the first and last charge with a reading. Null until two.
double? chargeKwhPerKm(List<LogEntry> charges) {
  final c = _withOdometer(charges);
  if (c.length < 2) return null;
  final km = c.last.odometer! - c.first.odometer!;
  if (km <= 0) return null;
  return c.skip(1).fold<double>(0, (s, e) => s + (e.quantity ?? 0)) / km;
}

DateTime _yearAgo(DateTime now) => DateTime(now.year - 1, now.month, now.day);
DateTime _tomorrow(DateTime now) => DateTime(now.year, now.month, now.day + 1);

/// Last 12 months' spend over the distance covered in that time. Null under 100 km.
double? costPerKm(List<LogEntry> entries, List<ServiceLog> services, String vehicleId, DateTime now) {
  final from = _yearAgo(now), to = _tomorrow(now);
  final readings = [
    for (final e in entries)
      if (e.vehicleId == vehicleId && e.odometer != null && !e.date.isBefore(from) && e.date.isBefore(to)) e.odometer!
  ];
  if (readings.length < 2) return null;
  final km = readings.reduce(max) - readings.reduce(min);
  if (km < 100) return null;
  return totalFor(entries: entries, services: services, vehicleId: vehicleId, from: from, to: to) / km;
}

/// Last 12 months' spend over the months the car has been in the app (1 to 12).
double monthlyAverage(
    List<LogEntry> entries, List<ServiceLog> services, String vehicleId, DateTime carAddedAt, DateTime now) {
  final months = ((now.year - carAddedAt.year) * 12 + now.month - carAddedAt.month + 1).clamp(1, 12);
  return totalFor(entries: entries, services: services, vehicleId: vehicleId, from: _yearAgo(now), to: _tomorrow(now)) /
      months;
}
