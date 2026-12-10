import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_provider.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';
import 'package:ggt_assignment/features/maintenance/task_tile.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

const _commonJobs = [
  'Oil change',
  'Tyre rotation',
  'Brake check',
  'Air filter',
  'Battery check',
  'Annual inspection',
];

class AddEditTaskScreen extends StatefulWidget {
  final MaintenanceTask? task;
  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _form = GlobalKey<FormState>();
  late final _job = TextEditingController(text: widget.task?.task);
  late final _mileage =
      TextEditingController(text: widget.task == null ? null : '${toDisplay(widget.task!.mileage)}');
  late final String _mileageShown = _mileage.text;
  late DateTime _due = widget.task?.dueDate ?? DateTime.now().add(const Duration(days: 30));
  late String? _vehicleId = widget.task?.vehicleId;
  bool _saving = false;

  bool get _editing => widget.task != null;

  @override
  void initState() {
    super.initState();
    // With one car there is nothing to choose.
    final cars = context.read<VehicleProvider>().vehicles;
    if (_vehicleId == null && cars.length == 1) _vehicleId = cars.first.id;
  }

  @override
  void dispose() {
    _job.dispose();
    _mileage.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      helpText: 'Due date',
    );
    if (picked != null) setState(() => _due = DateTime(picked.year, picked.month, picked.day));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final vehicle = context.read<VehicleProvider>().vehicles.firstWhere((v) => v.id == _vehicleId);
    final task = MaintenanceTask(
      id: widget.task?.id,
      task: _job.text.trim(),
      // Convert only if edited, so km<->mi rounding never drifts the stored value.
      mileage: widget.task != null && _mileage.text == _mileageShown
          ? widget.task!.mileage
          : fromDisplay(int.parse(_mileage.text)),
      dueDate: DateTime(_due.year, _due.month, _due.day),
      vehicleId: vehicle.id!,
      vehicleName: vehicle.displayName,
      isCompleted: widget.task?.isCompleted ?? false,
    );
    final p = context.read<MaintenanceProvider>();
    setState(() => _saving = true);
    final ok = await runAction(() => _editing ? p.updateTask(task) : p.addTask(task),
        done: _editing ? 'Job saved' : '${task.task} booked for ${longDate(task.dueDate)}');
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
    }
  }

  void _done() {
    markDone(context, widget.task!); // saves after the Undo window, so don't wait
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final before = context.read<MaintenanceProvider>().tasks.length;
    await deleteTask(context, widget.task!);
    if (mounted && context.read<MaintenanceProvider>().tasks.length != before) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final cars = context.watch<VehicleProvider>().vehicles;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Edit job' : 'New job'),
        actions: [
          if (_editing)
            IconButton(tooltip: 'Delete job', icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text('CAR', style: printLabel(context)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
                isExpanded: true,
              initialValue: cars.any((v) => v.id == _vehicleId) ? _vehicleId : null,
              hint: const Text('Choose a car'),
              items: [
                for (final v in cars) DropdownMenuItem(value: v.id, child: Text(v.displayName)),
              ],
              onChanged: (v) => setState(() => _vehicleId = v),
              validator: (v) => v == null ? 'Choose which car this job is for' : null,
            ),
            const SizedBox(height: 24),
            Text('JOB', style: printLabel(context)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _job,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'What needs doing?'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Describe the job' : null,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final j in _commonJobs)
                  ActionChip(
                    label: Text(j),
                    onPressed: () => setState(() => _job.text = j),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text('WHEN', style: printLabel(context)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        hintText: 'Due date',
                        suffixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(longDate(_due), style: t.bodyLarge),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _mileage,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(hintText: 'Due at ($unitLabel)', suffixText: unitLabel),
                    validator: (v) =>
                        int.tryParse(v ?? '') == null ? 'Enter the $unitLabel it is due at' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(reminderNote(),
                style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_editing ? 'Save changes' : 'Book job'),
            ),
            if (_editing) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _saving ? null : _done,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Mark done'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
