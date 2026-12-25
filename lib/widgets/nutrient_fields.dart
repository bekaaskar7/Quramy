import 'package:material_ui/material_ui.dart';

import '../models/nutrient.dart';
import '../utils/context_ext.dart';

/// Шесть числовых полей на 100 г. Пустое поле значит «не указано».
class NutrientFields extends StatelessWidget {
  const NutrientFields({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final Map<Nutrient, double> initial;
  final void Function(Nutrient nutrient, double? value) onChanged;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (final n in Nutrient.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextFormField(
                initialValue:
                    initial[n] == null ? null : context.number(initial[n]!),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: context.l10n.nutrient(n.name),
                  suffixText: context.l10n.unit(n.name),
                ),
                validator: (v) => v!.trim().isEmpty || n.parse(v) != null
                    ? null
                    : context.l10n.errNumber(n.max.toInt()),
                onChanged: (v) => onChanged(n, n.parse(v)),
              ),
            ),
        ],
      );
}
