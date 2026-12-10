import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/log/log_entry_screen.dart';
import 'package:ggt_assignment/features/log/log_math.dart';
import 'package:ggt_assignment/features/log/log_provider.dart';
import 'package:ggt_assignment/features/service_history/service_log.dart';
import 'package:ggt_assignment/features/service_history/service_provider.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';
import 'package:ggt_assignment/features/vehicles/vehicle.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

part 'log_tiles.dart';

enum _Filter { all, fuel, services, bills }

/// One row of the timeline: an entry (or one payment of a repeating bill) or a service.
class _Row {
  final DateTime date;
  final LogEntry? entry;
  final ServiceLog? service;
  const _Row(this.date, {this.entry, this.service});
}

const _kmPerMile = 1.609344;
String _carName(Vehicle v) => v.nickname ?? v.displayName;
DateTime _tomorrow() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day + 1);
}

/// Fill-ups, charges, bills and services in one timeline, with totals per month and per car.
class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  String? _car; // null = all cars
  _Filter _filter = _Filter.all;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  bool _shows(_Row r) => switch (_filter) {
        _Filter.all => true,
        _Filter.fuel => r.entry != null && r.entry!.kind != LogKind.bill,
        _Filter.services => r.service != null,
        _Filter.bills => r.entry?.kind == LogKind.bill,
      };

  @override
  Widget build(BuildContext context) {
    context.watch<SettingsProvider>(); // redraw when units, currency or date format change
    final cars = context.watch<VehicleProvider>().vehicles;
    final entries = context.watch<LogProvider>().entries;
    final services = context.watch<ServiceProvider>().serviceLogs;
    if (_car != null && !cars.any((v) => v.id == _car)) _car = null;
    // With one car there's nothing to compare: show its own numbers.
    final car = _car ?? (cars.length == 1 ? cars.first.id : null);

    final tomorrow = _tomorrow();
    final rows = <_Row>[
      for (final e in entries)
        if (car == null || e.vehicleId == car)
          for (final d in occurrences(e, DateTime(1900), tomorrow)) _Row(d, entry: e),
      for (final s in services)
        if (car == null || s.vehicleId == car) _Row(s.completedDate, service: s),
    ].where(_shows).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final byMonth = <DateTime, List<_Row>>{};
    for (final r in rows) {
      byMonth.putIfAbsent(DateTime(r.date.year, r.date.month), () => []).add(r);
    }
    final nothing = entries.isEmpty && services.isEmpty;

    return Scaffold(
      floatingActionButton: cars.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: 'log-fab', // the dashboard's tabs are all built at once: tags must differ
              onPressed: () => openLogEntry(context, vehicleId: car),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Log'),
            ),
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Log')),
          if (nothing)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: EmptyState(
                  title: 'Nothing logged yet',
                  body: "Log your first fill-up and I'll start tracking what your car costs.",
                ),
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (cars.length > 1) ...[
                      DropdownButtonFormField<String?>(
                          isExpanded: true,
                        initialValue: _car,
                        decoration: const InputDecoration(labelText: 'Car'),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('All cars')),
                          for (final v in cars) DropdownMenuItem(value: v.id, child: Text(_carName(v))),
                        ],
                        onChanged: (v) => setState(() => _car = v),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _Summary(
                      month: _month,
                      car: car == null ? null : cars.firstWhere((v) => v.id == car),
                      cars: cars,
                      entries: entries,
                      services: services,
                      onStep: (m) => setState(() => _month = DateTime(_month.year, _month.month + m)),
                    ),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, children: [
                      for (final f in _Filter.values)
                        ChoiceChip(
                          label: Text(switch (f) {
                            _Filter.all => 'All',
                            _Filter.fuel => 'Fuel',
                            _Filter.services => 'Services',
                            _Filter.bills => 'Bills',
                          }),
                          selected: _filter == f,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                    ]),
                  ],
                ),
              ),
            ),
            if (rows.isEmpty)
              const SliverToBoxAdapter(
                child: EmptyState(title: 'Nothing here yet', body: 'Try another filter or car.'),
              ),
            for (final m in byMonth.entries) ...[
              // The stepper above already names the month it shows.
              SliverToBoxAdapter(
                  child: m.key == _month
                      ? const SizedBox(height: 8)
                      : SectionHeader(DateFormat('MMMM yyyy').format(m.key))),
              SliverToBoxAdapter(
                child: Grouped(indent: 56, children: [
                  for (final r in m.value) _tile(context, r, cars, showCar: car == null),
                ]),
              ),
            ],
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, _Row r, List<Vehicle> cars, {required bool showCar}) {
    String carName(String id) => cars.where((v) => v.id == id).map(_carName).firstOrNull ?? '';
    if (r.service != null) return _ServiceTile(r.service!, showCar: showCar ? carName(r.service!.vehicleId) : null);
    final e = r.entry!;
    final tile = _EntryTile(e, r.date, showCar: showCar ? carName(e.vehicleId) : null);
    // A repeating bill is one rule: delete it from the entry, not by swiping one payment.
    if (e.repeatEvery != null) return tile;
    return Dismissible(
      key: ValueKey('${e.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.onErrorContainer),
      ),
      confirmDismiss: (_) async {
        _deleteWithUndo(e);
        return true;
      },
      child: tile,
    );
  }

  /// Hides the entry at once and deletes it only if Undo isn't tapped.
  Future<void> _deleteWithUndo(LogEntry e) async {
    final p = context.read<LogProvider>();
    p.hold(e.id!, true);
    if (await showUndo('Entry deleted')) {
      p.hold(e.id!, false);
      return;
    }
    try {
      await p.remove(e.id!);
    } catch (err) {
      debugPrint('Log delete failed: $err');
      p.hold(e.id!, false);
      showToast(message: "Couldn't delete, try again.");
    }
  }
}
