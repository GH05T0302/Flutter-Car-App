part of 'log_screen.dart';

// The Log's month summary, car figures and rows.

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
                  '${car == null ? '' : '${_carName(car!)} · '}${DateFormat('MMMM yyyy').format(month)}',
                  style: groupLabel(context),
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
                  Text(money(total(car?.id)), style: t.displayMedium),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Icon(icon, color: c.onSurfaceVariant),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Icon(Icons.build_outlined, color: c.onSurfaceVariant),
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
