import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/features/maintenance/add_edit_task_screen.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_provider.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';

/// Runs a data call and reports failure instead of throwing into the UI.
/// Returns true on success so forms only close once the data is saved.
Future<bool> runAction(Future<void> Function() action, {String? done}) async {
  try {
    await action();
    if (done != null) showToast(message: done);
    return true;
  } catch (e) {
    showToast(message: "That didn't save. Check your connection and try again.");
    debugPrint('Action failed: $e');
    return false;
  }
}

void openTaskEditor(BuildContext context, {MaintenanceTask? task}) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => AddEditTaskScreen(task: task)),
  );
}

/// Hides the job straight away and only writes it to History once the Undo
/// snackbar closes. shortcut: if the app is killed in those seconds the job
/// stays booked; move to a server-side undo if that ever matters.
Future<bool> markDone(BuildContext context, MaintenanceTask t) async {
  final p = context.read<MaintenanceProvider>();
  p.hold(t.id!, true);
  if (await showUndo('${t.task} logged in History')) {
    p.hold(t.id!, false);
    return false;
  }
  final ok = await runAction(() => p.completeTask(t));
  if (!ok) p.hold(t.id!, false);
  return ok;
}

Future<bool> snoozeWeek(BuildContext context, MaintenanceTask t) async {
  final p = context.read<MaintenanceProvider>();
  const week = Duration(days: 7);
  if (!await runAction(() => p.snoozeTask(t, week))) return false;
  if (await showUndo('${t.task} moved to ${longDate(t.dueDate.add(week))}')) {
    await runAction(() => p.snoozeTask(t, Duration.zero)); // back to the original date
  }
  return true;
}

Future<void> deleteTask(BuildContext context, MaintenanceTask t) async {
  final p = context.read<MaintenanceProvider>();
  final ok = await confirmDestructive(context,
      title: 'Delete this job?',
      body: '"${t.task}" for ${t.vehicleName} will be removed and its reminder cancelled.',
      action: 'Delete');
  if (ok) await runAction(() => p.removeTask(t.id!), done: 'Job deleted');
}

enum _Act { done, snooze, edit, delete }

/// One scheduled job: date block, job and car, urgency badge, and its actions.
class TaskTile extends StatelessWidget {
  final MaintenanceTask task;
  const TaskTile(this.task, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final accent = switch (dueState(task.dueDate)) {
      DueState.overdue => c.error,
      _ => c.primary,
    };
    return InkWell(
      onTap: () => openTaskEditor(context, task: task),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 4, 10),
        child: Row(
          children: [
            DateBlock(task.dueDate, accent: accent),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.task,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('${task.vehicleName} · ${km(task.mileage)}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: c.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  DueBadge(task.dueDate),
                ],
              ),
            ),
            PopupMenuButton<_Act>(
              tooltip: 'Job actions',
              onSelected: (a) => switch (a) {
                _Act.done => markDone(context, task),
                _Act.snooze => snoozeWeek(context, task),
                _Act.edit => openTaskEditor(context, task: task),
                _Act.delete => deleteTask(context, task),
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: _Act.done, child: ListTile(leading: Icon(Icons.check_rounded), title: Text('Mark done'))),
                PopupMenuItem(value: _Act.snooze, child: ListTile(leading: Icon(Icons.snooze_rounded), title: Text('Snooze a week'))),
                PopupMenuItem(value: _Act.edit, child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Edit'))),
                PopupMenuItem(value: _Act.delete, child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Delete'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
