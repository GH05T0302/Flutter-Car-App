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
              SliverToBoxAdapter(child: SectionHeader(DateFormat('MMMM yyyy').format(m.key))),
              SliverList.separated(
                itemCount: m.value.length,
                itemBuilder: (_, i) => _tile(context, m.value[i], cars, showCar: car == null),
                separatorBuilder: (_, __) => const Divider(indent: 72),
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

class _Summary extends StatelessWidget {
  final DateTime month;
  final Vehicle? car;
  final List<Vehicle> cars;
  final List<LogEntry> entries;
  final List<ServiceLog> services;
  final ValueChanged<int> onStep;
  const _Summary({
    required this.month,
    required this.car,
    required this.cars,
    required this.entries,
    required this.services,
    required this.onStep,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final end = DateTime(month.year, month.month + 1);
    final to = end.isBefore(_tomorrow()) ? end : _tomorrow(); // future payments aren't spent yet
    double total(String? id) =>
        totalFor(entries: entries, services: services, vehicleId: id, from: month, to: to);
    final isNow = month.year == now.year && month.month == now.month;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              IconButton(tooltip: 'Previous month', icon: const Icon(Icons.chevron_left), onPressed: () => onStep(-1)),
              Expanded(
                child: Text(
                  '${car == null ? '' : '${_carName(car!).toUpperCase()} · '}${DateFormat('MMMM yyyy').format(month).toUpperCase()}',
                  style: printLabel(context),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                  tooltip: 'Next month',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: isNow ? null : () => onStep(1)),
            ]),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(money(total(car?.id)), style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  if (car == null)
                    for (final v in cars)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(children: [
                          Expanded(child: Text(_carName(v), style: t.bodyMedium)),
                          Text(money(total(v.id)), style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                        ]),
                      )
                  else
                    _CarNumbers(car: car!, entries: entries, services: services),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Economy, cost per distance and monthly average for one car; each hidden until it means something.
class _CarNumbers extends StatelessWidget {
  final Vehicle car;
  final List<LogEntry> entries;
  final List<ServiceLog> services;
  const _CarNumbers({required this.car, required this.entries, required this.services});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final mine = entries.where((e) => e.vehicleId == car.id).toList();
    final fuel = fuelEconomyKm(mine.where((e) => e.kind == LogKind.fuel).toList());
    final charge = chargeKwhPerKm(mine.where((e) => e.kind == LogKind.charge).toList());
    final perKm = costPerKm(entries, services, car.id!, now);
    final added = car.createdAt ??
        (mine.isEmpty ? now : mine.map((e) => e.date).reduce((a, b) => a.isBefore(b) ? a : b));
    final stats = <(String, String)>[
      if (fuel != null) ('Economy', fuelEconomy(fuel * 100, 100)!),
      if (charge != null) ('Charging', chargeEconomy(charge * 100, 100)!),
      if (perKm != null) ('Per $unitLabel', money(Fmt.units == Units.km ? perKm : perKm * _kmPerMile)),
      ('Per month', money(monthlyAverage(entries, services, car.id!, added, now))),
    ];
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 24,
      runSpacing: 8,
      children: [
        for (final (label, value) in stats)
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
            Text(value, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ]),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  final LogEntry e;
  final DateTime date;
  final String? showCar;
  const _EntryTile(this.e, this.date, {this.showCar});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final (icon, title) = switch (e.kind) {
      LogKind.fuel => (Icons.local_gas_station_outlined, 'Fill-up'),
      LogKind.charge => (Icons.bolt_outlined, 'Charge'),
      LogKind.bill => (Icons.receipt_long_outlined, e.category ?? 'Bill'),
    };
    final q = e.quantity;
    final details = [
      longDate(date),
      if (q != null && e.kind == LogKind.fuel) '${volumeToDisplay(q).toStringAsFixed(1)} $volumeLabel',
      if (q != null && e.kind == LogKind.charge) '${q.toStringAsFixed(q % 1 == 0 ? 0 : 1)} kWh',
      if (e.repeatEvery != null) e.repeatEvery == Repeat.month ? 'Repeats monthly' : 'Repeats yearly',
      if (e.odometer != null && e.repeatEvery == null) distance(e.odometer!),
    ];
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: CircleAvatar(backgroundColor: c.secondaryContainer, child: Icon(icon, color: c.onSecondaryContainer)),
      title: Text([title, if (showCar != null) showCar].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(details.join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(money(e.amount), style: Theme.of(context).textTheme.titleSmall),
      onTap: () => openLogEntry(context, entry: e),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final ServiceLog s;
  final String? showCar;
  const _ServiceTile(this.s, {this.showCar});

  Future<void> _editCost(BuildContext context) async {
    final ctl = TextEditingController(text: s.cost?.toStringAsFixed(2));
    final value = await showDialog<double?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cost of this service'),
        content: TextField(
          controller: ctl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(prefixText: Fmt.currency, hintText: '0.00'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctl.text.trim().isEmpty ? -1 : parseNumber(ctl.text) ?? double.nan),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    // Not disposed here: the dialog's TextField still uses it while closing. It has no listeners to leak.
    if (value == null || !context.mounted) return;
    if (value.isNaN) return showToast(message: 'Enter a number, like 69.00');
    try {
      // An empty amount clears the cost.
      await context.read<ServiceProvider>().setCost(s.id!, value < 0 ? null : value);
    } catch (err) {
      debugPrint('Service cost failed: $err');
      showToast(message: "Couldn't save, try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final late = -daysUntil(s.dueDate, now: s.completedDate);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: CircleAvatar(backgroundColor: c.tertiaryContainer, child: Icon(Icons.build_outlined, color: c.onTertiaryContainer)),
      title: Text([s.task, if (showCar != null) showCar].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${longDate(s.completedDate)} · ${late > 0 ? '$late ${late == 1 ? 'day' : 'days'} late' : 'on time'}',
        style: late > 0 ? TextStyle(color: c.error) : null,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: s.cost == null
          ? Text('Add cost', style: t.labelLarge?.copyWith(color: c.primary))
          : Text(money(s.cost!), style: t.titleSmall),
      onTap: () => _editCost(context),
    );
  }
}
