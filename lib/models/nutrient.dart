/// Пищевая ценность на 100 г. [key] — имя поля в Open Food Facts.
enum Nutrient {
  kcal('energy-kcal_100g', 900),
  protein('proteins_100g', 100),
  fat('fat_100g', 100),
  carbs('carbohydrates_100g', 100),
  sugar('sugars_100g', 100),
  salt('salt_100g', 100);

  const Nutrient(this.key, this.max);

  final String key;

  /// Больше этого в 100 г не бывает.
  final double max;

  /// Понимает и «12.5», и «12,5». null — не число или вне границ.
  double? parse(String text) {
    final v = double.tryParse(text.trim().replaceAll(',', '.'));
    return v != null && v >= 0 && v <= max ? v : null;
  }

  /// Читает значения и из ответа API (по [key]), и из Firestore (по имени).
  static Map<Nutrient, double> read(
    Map<Object?, Object?>? map,
    String Function(Nutrient n) keyOf,
  ) =>
      {
        for (final n in values)
          n: ?n.parse('${map?[keyOf(n)]}'),
      };

  static Map<Nutrient, double> fromMap(Object? map) =>
      read(map as Map?, (n) => n.name);

  static Map<String, double> toMap(Map<Nutrient, double> values) =>
      {for (final e in values.entries) e.key.name: e.value};
}
