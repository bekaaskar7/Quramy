import 'package:material_ui/material_ui.dart';

import '../models/allergen.dart';

/// Состав, где аллергены выделены жирным, как требуют на упаковках в ЕС.
class IngredientsText extends StatelessWidget {
  const IngredientsText(this.text, {super.key});

  final String text;

  static final _allergens = RegExp(
    '(?<!\\p{L})(?:${Allergen.values.map((a) => a.pattern).join('|')})\\p{L}*',
    caseSensitive: false,
    unicode: true,
  );

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    text.splitMapJoin(
      _allergens,
      onMatch: (m) {
        spans.add(
          TextSpan(
            text: m[0],
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              decoration: TextDecoration.underline,
            ),
          ),
        );
        return '';
      },
      onNonMatch: (t) {
        spans.add(TextSpan(text: t));
        return '';
      },
    );
    return Text.rich(
      TextSpan(children: spans),
      style: Theme.of(context).textTheme.bodyLarge,
    );
  }
}
