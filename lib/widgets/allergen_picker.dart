import 'package:material_ui/material_ui.dart';

import '../models/allergen.dart';
import '../utils/context_ext.dart';

class AllergenPicker extends StatelessWidget {
  const AllergenPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Set<Allergen> selected;
  final ValueChanged<Set<Allergen>> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final a in Allergen.values)
          FilterChip(
            label: Text(context.l10n.allergen(a.name)),
            selected: selected.contains(a),
            labelStyle: TextStyle(
              color: selected.contains(a) ? scheme.onPrimary : scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (on) =>
                onChanged(on ? {...selected, a} : selected.difference({a})),
          ),
      ],
    );
  }
}
