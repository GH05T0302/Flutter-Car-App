import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/features/renewals/renewal.dart';
import 'package:ggt_assignment/features/renewals/renewal_form_screen.dart';
import 'package:ggt_assignment/features/renewals/renewal_provider.dart';
import 'package:ggt_assignment/features/renewals/renew_sheet.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

enum _Action { renewed, edit, delete }

/// Everything with an expiry date, soonest first: Overdue, This month, Later.
class RenewalsScreen extends StatelessWidget {
  const RenewalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<SettingsProvider>(); // redraw when the date format changes
    final cars = context.watch<VehicleProvider>().vehicles;
    final names = {for (final v in cars) v.id: v.nickname ?? v.displayName};
    // A renewal whose car is gone (or not loaded yet) is not shown.
    final all = context
        .watch<RenewalProvider>()
        .renewals
        .where((r) => r.vehicleId == null || names.containsKey(r.vehicleId))
        .toList();
    final groups = <String, List<Renewal>>{'Overdue': [], 'This month': [], 'Later': []};
    for (final r in all) {
      final d = daysUntil(r.dueDate);
      groups[d < 0 ? 'Overdue' : (d <= 30 ? 'This month' : 'Later')]!.add(r);
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'renewals-fab', // the dashboard's tabs are all built at once: tags must differ
        onPressed: () => openRenewal(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New renewal'),
      ),
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Renewals')),
          if (all.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: EmptyState(
                  title: 'No renewals yet',
                  body: "Add your MOT, insurance or road tax and I'll remind you before it runs out.",
                ),
              ),
            )
          else
            for (final g in groups.entries)
              if (g.value.isNotEmpty) ...[
                SliverToBoxAdapter(child: SectionHeader(g.key)),
                SliverToBoxAdapter(
                  child: Grouped(indent: 72, children: [
                    for (final r in g.value) RenewalTile(r, owner: r.vehicleId == null ? 'You' : names[r.vehicleId]!),
                  ]),
                ),
              ],
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }
}

/// One renewal: its expiry as a date figure, what it is and whose, and how long is left.
class RenewalTile extends StatelessWidget {
  final Renewal r;
  final String owner;
  const RenewalTile(this.r, {super.key, required this.owner});

  /// Delete, or Remove for one that doesn't repeat (it's simply over). Same result.
  Future<void> _delete(BuildContext context) async {
    final verb = r.repeats ? 'Delete' : 'Remove';
    final ok = await confirmDestructive(context,
        title: '$verb ${r.title}?', body: 'Its reminders and photo go too.', action: verb);
    if (!ok || !context.mounted) return;
    try {
      await context.read<RenewalProvider>().remove(r.id!);
    } catch (err) {
      debugPrint('Renewal delete failed: $err');
      showToast(message: "Couldn't delete, try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final overdue = daysUntil(r.dueDate) < 0;
    final c = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(12, 6, 0, 6),
      minLeadingWidth: 48,
      title: Row(children: [
        Flexible(child: Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
        if (r.documentPath != null) ...[
          const SizedBox(width: 6),
          Icon(Icons.description_outlined, size: 16, color: c.onSurfaceVariant, semanticLabel: 'Certificate saved'),
        ],
      ]),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(owner),
        const SizedBox(height: 2),
        DueBadge(r.dueDate),
      ]),
      leading: DateBlock(r.dueDate, accent: overdue ? c.error : null),
      onTap: () => openRenewal(context, renewal: r),
      trailing: PopupMenuButton<_Action>(
        tooltip: 'More',
        onSelected: (a) => switch (a) {
          _Action.renewed => renew(context, r),
          _Action.edit => openRenewal(context, renewal: r),
          _Action.delete => _delete(context),
        },
        itemBuilder: (context) => [
          if (r.repeats) menuItem(context, _Action.renewed, Icons.event_available_outlined, 'Renewed'),
          menuItem(context, _Action.edit, Icons.edit_outlined, 'Edit'),
          r.repeats
              ? menuItem(context, _Action.delete, Icons.delete_outline, 'Delete', destructive: true)
              : menuItem(context, _Action.delete, Icons.check_circle_outline, 'Remove', destructive: true),
        ],
      ),
    );
  }
}
