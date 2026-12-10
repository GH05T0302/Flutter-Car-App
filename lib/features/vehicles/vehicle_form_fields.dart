part of 'vehicle_form_screen.dart';

// Fields the car form is built from.

/// The car's paint in the app: its lead card and swatch. Saved on this phone as soon as it's tapped.
class _PaintPicker extends StatelessWidget {
  final String carId;
  const _PaintPicker({required this.carId});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final chosen = settings.paintOf(carId, paints.length);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 6, runSpacing: 6, children: [
      for (var i = 0; i < paints.length; i++)
        Tooltip(
          message: paints[i].name,
          child: Semantics(
            label: paints[i].name,
            selected: i == chosen,
            button: true,
            child: InkResponse(
              onTap: () => settings.setPaint(carId, i),
              radius: 26,
              child: Padding(padding: const EdgeInsets.all(6), child: PaintSwatch(paints[i].color, size: 36, selected: i == chosen)),
            ),
          ),
        ),
      ]),
      const SizedBox(height: 4),
      Text(paints[chosen].name, style: Theme.of(context).textTheme.bodyMedium),
    ]);
  }
}

/// A text field that suggests from a list but accepts anything typed.
class _Lookup extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final Future<Iterable<String>> Function(String query) options;
  final FormFieldValidator<String>? validator;
  const _Lookup({required this.controller, required this.hint, required this.options, this.validator});

  @override
  State<_Lookup> createState() => _LookupState();
}

class _LookupState extends State<_Lookup> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focus,
      optionsBuilder: (v) => widget.options(v.text),
      fieldViewBuilder: (context, controller, focus, onSubmitted) => TextFormField(
        controller: controller,
        focusNode: focus,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: widget.hint, suffixIcon: const Icon(Icons.search_rounded)),
        validator: widget.validator,
        onFieldSubmitted: (_) => onSubmitted(),
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          color: c.surfaceContainerLowest,
          elevation: 8,
          shadowColor: c.shadow.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.7)),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 280, maxWidth: MediaQuery.of(context).size.width - 40),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 6),
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (_, i) {
                final o = options.elementAt(i);
                return ListTile(dense: true, title: Text(o), onTap: () => onSelected(o));
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  const _Choice({required this.hint, required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
      isExpanded: true,
        key: ValueKey('$hint-$value'),
        initialValue: items.contains(value) ? value : null,
        decoration: InputDecoration(labelText: hint),
        items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i))],
        onChanged: onChanged,
      );
}
