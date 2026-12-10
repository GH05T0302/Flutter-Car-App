import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/core/widgets/service_sticker.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_provider.dart';
import 'package:ggt_assignment/features/maintenance/task_list_screen.dart';
import 'package:ggt_assignment/features/maintenance/task_tile.dart';
import 'package:ggt_assignment/features/log/log_screen.dart';
import 'package:ggt_assignment/features/reminders/notification_taps.dart';
import 'package:ggt_assignment/features/renewals/renewal_form_screen.dart';
import 'package:ggt_assignment/features/renewals/renewal_provider.dart';
import 'package:ggt_assignment/features/renewals/renewals_screen.dart';
import 'package:ggt_assignment/features/vehicles/odometer_sheet.dart';
import 'package:ggt_assignment/features/settings/settings_screen.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_form_screen.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_list_screen.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

/// Signed-in shell: Home, Cars, Schedule, Log, Renewals.
class Dashboard extends StatefulWidget {
  final int initialIndex;
  const Dashboard({super.key, this.initialIndex = 0});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  late int _index = widget.initialIndex;

  void _go(int i) => setState(() => _index = i);

  @override
  void initState() {
    super.initState();
    notificationTaps.addListener(_openTap);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTap()); // tapped before sign-in or launch
  }

  @override
  void dispose() {
    notificationTaps.removeListener(_openTap);
    super.dispose();
  }

  /// Opens what a tapped notification is about, once.
  Future<void> _openTap() async {
    final p = notificationTaps.value;
    if (p == null || !mounted) return;
    notificationTaps.value = null;
    if (p.startsWith('job:')) {
      _go(2);
    } else if (p == 'odometer') {
      await showOdometerSheet(context);
    } else if (p.startsWith('renewal:')) {
      _go(4);
      final renewals = context.read<RenewalProvider>();
      await WidgetsBinding.instance.endOfFrame; // let the tab switch draw before pushing over it
      // At a cold start the renewals may still be on their way.
      for (var i = 0; i < 20 && !renewals.renewals.any((r) => r.id == p.substring(8)); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      final r = renewals.renewals.where((r) => r.id == p.substring(8)).firstOrNull;
      if (r != null && mounted) openRenewal(context, renewal: r);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeTab(onSeeSchedule: () => _go(2)),
          const VehicleListScreen(),
          const TaskListScreen(),
          const LogScreen(),
          const RenewalsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.directions_car_outlined),
              selectedIcon: Icon(Icons.directions_car_rounded),
              label: 'Cars'),
          NavigationDestination(
              icon: Icon(Icons.event_note_outlined),
              selectedIcon: Icon(Icons.event_note_rounded),
              label: 'Schedule'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Log'),
          NavigationDestination(
              icon: Icon(Icons.event_repeat_outlined), selectedIcon: Icon(Icons.event_repeat), label: 'Renewals'),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  final VoidCallback onSeeSchedule;
  const HomeTab({super.key, required this.onSeeSchedule});

  @override
  Widget build(BuildContext context) {
    context.watch<SettingsProvider>(); // redraw when units or date format change
    final tasks = context.watch<MaintenanceProvider>().tasks;
    final hasCars = context.watch<VehicleProvider>().vehicles.isNotEmpty;
    final next = tasks.isEmpty ? null : tasks.first;
    final rest = tasks.skip(1).take(4).toList();
    final reduce = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      floatingActionButton: hasCars && next != null
          ? FloatingActionButton.extended(
              heroTag: 'home-fab',
              onPressed: () => openTaskEditor(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New job'),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('I Am A Mechanic'),
            actions: [
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
              ),
              const SizedBox(width: 4),
            ],
          ),
          if (!hasCars)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              sliver: SliverToBoxAdapter(
                child: ServiceSticker(
                  task: null,
                  emptyTitle: 'Add your first car',
                  emptyBody: "Tell me what you drive and I'll keep its service sticker for you.",
                  emptyAction: 'Add a car',
                  onBook: () => openCarForm(context),
                ),
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              sliver: SliverToBoxAdapter(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: reduce ? 150 : 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  // Marking a job done peels the sticker up and away; the next one settles in.
                  transitionBuilder: (child, anim) {
                    final leaving = child.key != ValueKey(next?.id);
                    if (reduce || !leaving) return FadeTransition(opacity: anim, child: child);
                    // Peel: lifts from the top-right corner, curling up and away.
                    return AnimatedBuilder(
                      animation: anim,
                      child: child,
                      builder: (context, child) {
                        final p = 1 - anim.value;
                        return Opacity(
                          opacity: (1 - p * 1.4).clamp(0.0, 1.0),
                          child: Transform(
                            alignment: Alignment.topRight,
                            transform: Matrix4.identity()
                              ..translateByDouble(0, -90 * p, 0, 1)
                              ..rotateZ(0.22 * p)
                              ..rotateX(-0.5 * p),
                            child: child,
                          ),
                        );
                      },
                    );
                  },
                  child: ServiceSticker(
                    key: ValueKey(next?.id),
                    task: next,
                    onOpen: next == null ? null : () => openTaskEditor(context, task: next),
                    onDone: next == null ? null : () => markDone(context, next),
                    onSnooze: next == null ? null : () => snoozeWeek(context, next),
                    onBook: () => openTaskEditor(context),
                  ),
                ),
              ),
            ),
            if (rest.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: SectionHeader(
                  'Coming up',
                  trailing: TextButton(onPressed: onSeeSchedule, child: const Text('See schedule')),
                ),
              ),
              SliverList.separated(
                itemCount: rest.length,
                itemBuilder: (_, i) => TaskTile(rest[i]),
                separatorBuilder: (_, __) => const Divider(indent: 88),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
          ],
        ],
      ),
    );
  }
}
