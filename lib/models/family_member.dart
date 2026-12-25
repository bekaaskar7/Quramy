import 'package:equatable/equatable.dart';

import 'allergen.dart';
import 'nutrient.dart';

/// Основная сущность: человек и то, что ему нельзя.
class FamilyMember extends Equatable {
  const FamilyMember({
    this.id = '',
    required this.name,
    this.emoji = '🙂',
    this.allergens = const {},
    this.limits = const {},
    this.note = '',
  });

  /// Пустой id — запись ещё не сохранена.
  final String id;
  final String name;
  final String emoji;
  final Set<Allergen> allergens;

  /// Личные нормы: не больше стольких граммов (ккал) на 100 г продукта.
  final Map<Nutrient, double> limits;

  /// Что делать при реакции. Показываем, когда продукт опасен.
  final String note;

  factory FamilyMember.fromMap(String id, Map<String, dynamic> map) =>
      FamilyMember(
        id: id,
        name: map['name'] as String? ?? '',
        emoji: map['emoji'] as String? ?? '🙂',
        allergens: Allergen.fromNames(map['allergens'] as List? ?? const []),
        limits: Nutrient.fromMap(map['limits']),
        note: map['note'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'emoji': emoji,
        'allergens': [for (final a in allergens) a.name],
        'limits': Nutrient.toMap(limits),
        'note': note,
      };

  @override
  List<Object?> get props => [id, name, emoji, allergens, limits, note];
}
