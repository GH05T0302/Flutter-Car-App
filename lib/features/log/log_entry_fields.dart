part of 'log_entry_screen.dart';

// Fields the log entry form is built from.

/// A tappable date in a filled field; with [onClear], a clear button replaces the calendar icon.
class _DateField extends StatelessWidget {
  final String label, text;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final String clearTooltip;
  const _DateField({required this.label, required this.text, required this.onTap, this.onClear, this.clearTooltip = 'Clear'});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: onClear == null
                ? const Icon(Icons.calendar_today_outlined)
                : IconButton(tooltip: clearTooltip, icon: const Icon(Icons.close), onPressed: onClear),
          ),
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      );
}

/// The receipt row: a new photo waiting to upload, the saved one, or a button to add one.
class _ReceiptField extends StatelessWidget {
  final XFile? photo;
  final String? existing;
  final VoidCallback onAdd, onRemovePhoto, onDropExisting;
  final void Function(String path) onView;
  const _ReceiptField(
      {required this.photo,
      required this.existing,
      required this.onAdd,
      required this.onView,
      required this.onRemovePhoto,
      required this.onDropExisting});

  @override
  Widget build(BuildContext context) {
    if (photo != null) {
      return Row(children: [
        ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(File(photo!.path), width: 64, height: 64, fit: BoxFit.cover)),
        const SizedBox(width: 12),
        const Expanded(child: Text('Receipt added')),
        IconButton(tooltip: 'Remove receipt', icon: const Icon(Icons.close), onPressed: onRemovePhoto),
      ]);
    }
    if (existing != null) {
      return Row(children: [
        const Icon(Icons.receipt_outlined),
        const SizedBox(width: 12),
        Expanded(child: TextButton(onPressed: () => onView(existing!), child: const Text('View receipt'))),
        IconButton(tooltip: 'Replace receipt', icon: const Icon(Icons.photo_camera_outlined), onPressed: onAdd),
        IconButton(tooltip: 'Remove receipt', icon: const Icon(Icons.close), onPressed: onDropExisting),
      ]);
    }
    return OutlinedButton.icon(
        onPressed: onAdd, icon: const Icon(Icons.photo_camera_outlined), label: const Text('Add receipt'));
  }
}

/// A bill's category and whether it repeats.
class _BillFields extends StatelessWidget {
  final String category;
  final ValueChanged<String> onCategory;
  final Repeat? repeat;
  final ValueChanged<Repeat?> onRepeat;
  const _BillFields({required this.category, required this.onCategory, required this.repeat, required this.onRepeat});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: billCategories.contains(category) ? category : 'Other',
          decoration: const InputDecoration(labelText: 'Category'),
          items: [for (final b in billCategories) DropdownMenuItem(value: b, child: Text(b))],
          onChanged: (v) => onCategory(v!),
        ),
        const SizedBox(height: 24),
        Text('Repeats', style: groupLabel(context)),
        const SizedBox(height: 8),
        SegmentedButton<Repeat?>(
          segments: const [
            ButtonSegment(value: null, label: Text('No')),
            ButtonSegment(value: Repeat.month, label: Text('Every month')),
            ButtonSegment(value: Repeat.year, label: Text('Every year')),
          ],
          selected: {repeat},
          onSelectionChanged: (s) => onRepeat(s.first),
        ),
      ]);
}
