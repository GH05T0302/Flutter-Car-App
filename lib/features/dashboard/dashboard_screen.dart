import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/core/widgets/service_sticker.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_provider.dart';
import 'package:ggt_assignment/features/maintenance/task_list_screen.dart';
import 'package:ggt_assignment/features/maintenance/task_tile.dart';
import 'package:ggt_assignment/features/service_history/service_log_screen.dart';
import 'package:ggt_assignment/features/settings/settings_screen.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_list_screen.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

/// Signed-in shell: Home, Cars, Schedule, History.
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
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeTab(onSeeSchedule: () => _go(2)),
          const VehicleListScreen(),
          const TaskListScreen(),
          const ServiceLogScreen(),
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
              icon: Icon(Icons.history_rounded), selectedIcon: Icon(Icons.history_rounded), label: 'History'),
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
    final tasks = context.watch<MaintenanceProvider>().tasks;
    final hasCars = context.watch<VehicleProvider>().vehicles.isNotEmpty;
    final next = tasks.isEmpty ? null : tasks.first;
    final rest = tasks.skip(1).take(4).toList();
    final reduce = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      floatingActionButton: hasCars && next != null
          ? FloatingActionButton.extended(
              onPressed: () => openTaskEditor(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New job'),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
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
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: EmptyState(
                  icon: Icons.directions_car_outlined,
                  title: 'Add your first car',
                  body: 'Tell me what you drive and I\'ll keep its service schedule for you.',
                  actionLabel: 'Add a car',
                  onAction: () => showVehicleSheet(context),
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
                    return FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween(begin: const Offset(0.06, -0.18), end: Offset.zero).animate(anim),
                        child: child,
                      ),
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
