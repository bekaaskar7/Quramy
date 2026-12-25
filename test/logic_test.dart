import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quramy/services/user_store.dart';
import 'package:quramy/models/allergen.dart';
import 'package:quramy/models/family_member.dart';
import 'package:quramy/models/nutrient.dart';
import 'package:quramy/models/product.dart';
import 'package:quramy/models/product_dto.dart';
import 'package:quramy/models/verdict.dart';
import 'package:quramy/utils/allergen_checker.dart';
import 'package:quramy/utils/app_failure.dart';
import 'package:quramy/utils/validators.dart';

const aisha = FamilyMember(id: '1', name: 'Айша', allergens: {Allergen.nuts});
const timur = FamilyMember(id: '2', name: 'Тимур', allergens: {Allergen.fish});

Product parse(Map<String, dynamic> product) =>
    ProductResponseDto.fromJson({'status': 1, 'product': product})
        .product!
        .toProduct('3017620422003');

void main() {
  group('вердикт', () {
    test('опасное идёт первым, у каждого свой результат', () {
      const p = Product(
        barcode: '1',
        contains: {Allergen.nuts},
        compositionKnown: true,
      );
      final r = checkProduct(p, [timur, aisha]);
      expect(r.map((v) => v.member.name), ['Айша', 'Тимур']);
      expect(r.map((v) => v.level), [VerdictLevel.danger, VerdictLevel.clear]);
      expect(r.first.found, {Allergen.nuts});
    });

    test('пустой состав — «нет данных», а не «не найдено»', () {
      const p = Product(barcode: '1', compositionKnown: false);
      expect(checkProduct(p, [aisha]).single.level, VerdictLevel.unknown);
    });

    test('известный аллерген важнее пустого состава', () {
      const p = Product(
        barcode: '1',
        contains: {Allergen.nuts},
        compositionKnown: false,
      );
      expect(checkProduct(p, [aisha]).single.level, VerdictLevel.danger);
    });

    test('следы', () {
      const p = Product(
        barcode: '1',
        traces: {Allergen.nuts},
        compositionKnown: true,
      );
      expect(checkProduct(p, [aisha]).single.level, VerdictLevel.traces);
    });
  });

  group('нормы БЖУ', () {
    const sweet = Product(
      barcode: '1',
      contains: {Allergen.nuts},
      nutrients: {Nutrient.sugar: 56.3, Nutrient.fat: 30.9},
      compositionKnown: true,
    );
    FamilyMember who(Map<Nutrient, double> limits, [Allergen? a]) =>
        FamilyMember(name: 'x', limits: limits, allergens: {?a});
    Verdict check(FamilyMember m) => checkProduct(sweet, [m]).single;

    test('выше нормы — «не подходит», ровно норма — можно', () {
      final v = check(who({Nutrient.sugar: 20, Nutrient.fat: 30.9}));
      expect(v.level, VerdictLevel.limit);
      expect(v.over, {Nutrient.sugar: 56.3});
      expect(check(who({Nutrient.fat: 30.9})).level, VerdictLevel.clear);
    });

    test('нужной цифры нет в базе — «нет данных»', () {
      expect(check(who({Nutrient.salt: 1})).level, VerdictLevel.unknown);
    });

    test('аллергия важнее нормы, но превышение тоже видно', () {
      final v = check(who({Nutrient.sugar: 20}, Allergen.nuts));
      expect(v.level, VerdictLevel.danger);
      expect(v.over.keys, [Nutrient.sugar]);
    });

    test('ввод и хранение', () {
      expect(Nutrient.fat.parse('12,5'), 12.5);
      expect(Nutrient.fat.parse('101'), isNull);
      expect(Nutrient.fat.parse('-1'), isNull);
      final m = who({Nutrient.kcal: 250});
      expect(FamilyMember.fromMap('', m.toMap()), m);
    });

    test('цифры из ответа API', () {
      final p = parse({
        'nutriments': {'sugars_100g': 56.3, 'fat_100g': '30.9', 'x': 1},
      });
      expect(p.nutrients, {Nutrient.fat: 30.9, Nutrient.sugar: 56.3});
    });
  });

  group('поиск в тексте', () {
    test('русский: состав и следы разделяются', () {
      final r = findInText(
        'Сахар, мука пшеничная, сухое молоко. Может содержать следы арахиса.',
      );
      expect(r.contains, {Allergen.gluten, Allergen.milk});
      expect(r.traces, {Allergen.peanuts});
    });

    test('казахский: жержаңғақ — это не жаңғақ', () {
      expect(findInText('қант, жержаңғақ').contains, {Allergen.peanuts});
      expect(findInText('қант, жаңғақ, сүт').contains,
          {Allergen.nuts, Allergen.milk});
    });

    test('английский: похожие слова не путаются', () {
      expect(findInText('cocoa butter, nutmeg, coconut, eggplant').contains,
          isEmpty);
      expect(findInText('HAZELNUTS (13%), skimmed MILK').contains,
          {Allergen.nuts, Allergen.milk});
    });
  });

  group('ответ API', () {
    test('Nutella: теги превращаются в аллергены', () {
      final p = parse({
        'product_name': 'Nutella',
        'ingredients_text': 'sugar, HAZELNUTS, MILK powder, lecithins (SOYA)',
        'allergens_tags': ['en:milk', 'en:nuts', 'en:soybeans'],
        'traces_tags': <String>[],
      });
      expect(p.contains, {Allergen.milk, Allergen.nuts, Allergen.soybeans});
      expect(p.compositionKnown, isTrue);
    });

    test('теги пустые, но аллерген есть в тексте', () {
      final p = parse({
        'ingredients_text_ru': 'фундук, сахар',
        'allergens_tags': <String>[],
      });
      expect(p.contains, {Allergen.nuts});
    });

    test('майонез без состава: compositionKnown = false', () {
      final p = parse({
        'product_name_ru': 'провансаль 3 желания',
        'allergens_tags': <String>[],
        'traces_tags': <String>[],
      });
      expect(p.name, 'провансаль 3 желания');
      expect(p.compositionKnown, isFalse);
    });
  });

  test('штрихкод: контрольная цифра', () {
    expect(isBarcode('3017620422003'), isTrue);
    expect(isBarcode('5449000000996'), isTrue);
    expect(isBarcode('3017620422004'), isFalse);
    expect(isBarcode('12ab'), isFalse);
    expect(isBarcode(''), isFalse);
  });

  test('чужие ошибки превращаются в наши', () {
    AppFailure dio(DioExceptionType t) => AppFailure.from(
          DioException(requestOptions: RequestOptions(), type: t),
        );
    AppFailure firebase(String code) =>
        AppFailure.from(FirebaseException(plugin: 'auth', code: code));

    expect(dio(DioExceptionType.connectionError), AppFailure.network);
    expect(dio(DioExceptionType.receiveTimeout), AppFailure.timeout);
    expect(firebase('invalid-credential'), AppFailure.invalidCredentials);
    expect(firebase('permission-denied'), AppFailure.permission);
    expect(AppFailure.from(StateError('x')), AppFailure.unknown);
  });

  group('список из Firestore: 0 значит «пусто, но это только кэш»', () {
    Stream<int> watch(Stream<int> source) => UserStore.trusted(
          source,
          (v) => v == 0,
          wait: const Duration(milliseconds: 30),
        );

    test('пустой кэш пропускаем и ждём сервер', () {
      expect(watch(Stream.fromIterable([0, 7])), emits(7));
    });
    test('сервер молчит — нет связи, потом данные всё же приходят', () {
      final late = Future.delayed(const Duration(milliseconds: 90), () => 7);
      expect(
        watch(Stream.fromFutures([Future.value(0), late])),
        emitsInOrder([emitsError(AppFailure.network), 7]),
      );
    });
    test('после надёжного ответа пустой список показываем', () {
      expect(watch(Stream.fromIterable([7, 0])), emitsInOrder([7, 0]));
    });
  });
}
