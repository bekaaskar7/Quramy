import 'package:quramy/models/allergen.dart';
import 'package:quramy/models/check_record.dart';
import 'package:quramy/models/family_member.dart';
import 'package:quramy/models/nutrient.dart';
import 'package:quramy/models/verdict.dart';

/// Пример для показа. Аллергии и нормы придуманы, продукты настоящие.
const demoFamily = [
  FamilyMember(
    id: 'me',
    name: 'Бекарыс',
    emoji: '👨',
    limits: {Nutrient.sugar: 25, Nutrient.fat: 20, Nutrient.kcal: 450},
  ),
  FamilyMember(
    id: 'a',
    name: 'Айша',
    emoji: '👧',
    allergens: {Allergen.nuts, Allergen.peanuts},
    note: 'лекарство в синем кармане рюкзака, позвонить маме',
  ),
  FamilyMember(
    id: 'b',
    name: 'Мама',
    emoji: '👩',
    allergens: {Allergen.eggs},
    limits: {Nutrient.salt: 1.2},
    note: 'таблетки в аптечке на кухне',
  ),
  FamilyMember(
    id: 'c',
    name: 'Тимур',
    emoji: '👦',
    allergens: {Allergen.fish},
    limits: {Nutrient.sugar: 20, Nutrient.fat: 25},
    note: 'не ждать, сразу звонить 103',
  ),
  FamilyMember(
    id: 'd',
    name: 'Әже',
    emoji: '👵',
    limits: {Nutrient.sugar: 5, Nutrient.salt: 0.5},
  ),
  FamilyMember(
    id: 'e',
    name: 'Данияр',
    emoji: '🙂',
    allergens: {Allergen.crustaceans, Allergen.sesame},
    note: 'друг, живёт рядом, телефон его мамы на холодильнике',
  ),
  FamilyMember(
    id: 'f',
    name: 'Аружан',
    emoji: '👶',
    allergens: {Allergen.milk, Allergen.soybeans},
    limits: {Nutrient.sugar: 10},
    note: 'позвонить педиатру',
  ),
];

/// Результаты посчитаны самим приложением для [demoFamily].
final demoHistory = [
  for (final (i, (barcode, name, level)) in _checked.indexed)
    CheckRecord(
      id: 'demo$i',
      barcode: barcode,
      productName: name,
      level: level,
      checkedAt: DateTime.now().subtract(Duration(hours: 3 + i * 9)),
    ),
];

const _checked = <(String, String, VerdictLevel)>[
  ('5000159461122', 'Snickers', VerdictLevel.danger),
  ('5449000000996', 'Coca Cola', VerdictLevel.limit),
  ('8076800195057', 'Spaghetti n°5', VerdictLevel.traces),
  ('3017620422003', 'Nutella', VerdictLevel.danger),
  ('5053990156009', 'Pringles Original', VerdictLevel.traces),
  ('4870035007451', 'провансаль 3 желания', VerdictLevel.unknown),
  ('7613034626844', 'Céréales Chocapic', VerdictLevel.traces),
  ('3175680011480', 'Sésame', VerdictLevel.danger),
  ('7622210449283', 'Prince', VerdictLevel.danger),
];
