import '../models/allergen.dart';
import '../models/family_member.dart';
import '../models/product.dart';
import '../models/verdict.dart';

/// Сравнивает продукт с аллергиями и нормами БЖУ каждого человека.
/// Самые опасные результаты идут первыми.
List<Verdict> checkProduct(Product product, List<FamilyMember> family) => [
      for (final member in family) _check(product, member),
    ]..sort((a, b) => a.level.index.compareTo(b.level.index));

Verdict _check(Product product, FamilyMember member) {
  final danger = member.allergens.intersection(product.contains);
  final traces = member.allergens.intersection(product.traces);
  final over = {
    for (final e in product.nutrients.entries)
      if (e.value > (member.limits[e.key] ?? double.infinity)) e.key: e.value,
  };
  // «Нет данных» нельзя показывать как «можно».
  final unknown = (!product.compositionKnown && member.allergens.isNotEmpty) ||
      member.limits.keys.any((n) => !product.nutrients.containsKey(n));

  return Verdict(
    member,
    danger.isNotEmpty
        ? VerdictLevel.danger
        : traces.isNotEmpty
            ? VerdictLevel.traces
            : over.isNotEmpty
                ? VerdictLevel.limit
                : unknown
                    ? VerdictLevel.unknown
                    : VerdictLevel.clear,
    found: danger.isNotEmpty ? danger : traces,
    over: over,
  );
}

final _mayContain = RegExp(
  r'мо(?:жет|гут) содержать|возможн\p{L}* (?:содержание|присутствие|наличие)|следы|may contain|traces of|болуы мүмкін',
  caseSensitive: false,
  unicode: true,
);

/// Ищет аллергены в тексте состава. Всё, что стоит после «может содержать»,
/// считается следами.
({Set<Allergen> contains, Set<Allergen> traces}) findInText(String text) {
  final split = _mayContain.firstMatch(text)?.start ?? text.length;
  Set<Allergen> find(String part) =>
      Allergen.values.where((a) => a.isIn(part)).toSet();

  final contains = find(text.substring(0, split));
  return (
    contains: contains,
    traces: find(text.substring(split)).difference(contains),
  );
}
