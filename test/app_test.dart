import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quramy/app.dart';
import 'package:quramy/models/allergen.dart';
import 'package:quramy/models/family_member.dart';
import 'package:quramy/models/nutrient.dart';
import 'package:quramy/models/product.dart';
import 'package:quramy/models/verdict.dart';
import 'package:quramy/services/prefs_service.dart';
import 'package:quramy/services/push_service.dart';
import 'package:quramy/utils/app_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

const nutella = '3017620422003';
const mayo = '4870035007451';
const missing = '4600494000010';
const aisha = FamilyMember(id: '1', name: 'Айша', allergens: {Allergen.nuts});

late FakeAuth auth;
late FakeFamily family;
late FakeHistory history;
late FakeProducts products;
late FakePush push;
late FakeProfile profile;

Future<void> start(
  WidgetTester tester, {
  bool signedIn = true,
  Map<String, Object> prefs = const {'language': 'ru'},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  if (signedIn) auth.email.value = 'a@b.kz';
  await tester.pumpWidget(
    QuramyApp(
      auth: auth,
      profile: profile,
      family: family,
      history: history,
      products: products,
      push: push,
      prefs: PrefsService(await SharedPreferences.getInstance()),
    ),
  );
  await settle(tester);
}

/// pumpAndSettle не подходит: линия сканера движется всегда.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await settle(tester);
}

/// Список строит только видимое, поэтому кнопку внизу сначала докручиваем.
Future<void> scrollAndTap(WidgetTester tester, String text) async {
  // После ввода экран сам доезжает до курсора, ждём конца.
  await settle(tester);
  await tester.scrollUntilVisible(
    find.text(text),
    150,
    scrollable: find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .hitTestable()
        .first,
  );
  await tester.ensureVisible(find.text(text));
  await tester.pump();
  await tapText(tester, text);
}

Future<void> checkBarcode(WidgetTester tester, String code) async {
  await tester.enterText(find.byType(TextFormField).first, code);
  await tapText(tester, 'Проверить');
}

void main() {
  setUp(() {
    auth = FakeAuth();
    family = FakeFamily([aisha]);
    history = FakeHistory();
    push = FakePush();
    profile = FakeProfile();
    products = FakeProducts(
      items: const {
        nutella: Product(
          barcode: nutella,
          name: 'Nutella',
          ingredients: 'сахар, фундук',
          contains: {Allergen.nuts},
          compositionKnown: true,
        ),
        mayo: Product(barcode: mayo, name: 'Майонез', compositionKnown: false),
      },
    );
  });

  testWidgets('регистрация: проверка полей, вход, имя в профиле', (t) async {
    await start(t, signedIn: false);
    await tapText(t, 'Нет аккаунта? Создать');
    await tapText(t, 'Создать аккаунт');
    expect(find.text('Проверьте адрес почты'), findsOneWidget);
    expect(auth.accounts, isEmpty);

    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(0), 'Бекарыс');
    await t.enterText(fields.at(1), 'a@b.kz');
    await t.enterText(fields.at(2), 'secret1');
    await tapText(t, 'Создать аккаунт');
    expect(find.text('Наведите на штрихкод'), findsOneWidget);
    expect(push.started, isTrue);
    expect(profile.data.value.name, 'Бекарыс');
  });

  testWidgets('вход с неверным паролем показывает ошибку', (t) async {
    await start(t, signedIn: false);
    await t.enterText(find.byType(TextFormField).at(0), 'a@b.kz');
    await t.enterText(find.byType(TextFormField).at(1), 'wrong-pass');
    await tapText(t, 'Войти');
    expect(find.text('Неверная почта или пароль.'), findsOneWidget);
  });

  testWidgets('опасный продукт: вердикт и запись в журнале', (t) async {
    await start(t);
    await checkBarcode(t, nutella);
    expect(find.text('Нельзя'), findsOneWidget);
    expect(find.text('Есть в составе: Орехи'), findsOneWidget);
    expect(history.data.value.single.level, VerdictLevel.danger);
  });

  testWidgets('нет состава: «Нет данных», затем ввод с упаковки', (t) async {
    await start(t);
    await checkBarcode(t, mayo);
    expect(find.text('Нет данных'), findsOneWidget);

    await tapText(t, 'Отметить состав с упаковки');
    await t.tap(find.text('Орехи').first);
    await t.pump();
    await scrollAndTap(t, 'Сохранить');
    expect(find.text('Нельзя'), findsOneWidget);
    expect(products.own[mayo]!.contains, {Allergen.nuts});
  });

  testWidgets('продукта нет в базе и неверный штрихкод', (t) async {
    await start(t);
    await checkBarcode(t, '123');
    expect(find.textContaining('Проверьте цифры'), findsOneWidget);
    await checkBarcode(t, missing);
    expect(find.text('Этого продукта нет в базе'), findsOneWidget);
  });

  testWidgets('нет сети: ошибка, «Повторить» помогает', (t) async {
    products.failure = AppFailure.network;
    await start(t);
    await checkBarcode(t, nutella);
    expect(find.textContaining('Нет связи'), findsOneWidget);
    products.failure = null;
    await tapText(t, 'Повторить');
    expect(find.text('Нельзя'), findsOneWidget);
  });

  testWidgets('журнал не сохранился, но вердикт виден', (t) async {
    history.failure = AppFailure.permission;
    await start(t);
    await checkBarcode(t, nutella);
    expect(find.text('Нельзя'), findsOneWidget);
    expect(find.textContaining('Нет доступа'), findsOneWidget);
  });

  testWidgets('заметка видна только у того, кому нельзя', (t) async {
    family = FakeFamily(const [
      FamilyMember(id: '1', name: 'Айша', allergens: {Allergen.nuts}, note: 'звонить 103'),
      FamilyMember(id: '2', name: 'Тимур', allergens: {Allergen.fish}, note: 'не показывать'),
    ]);
    await start(t);
    await checkBarcode(t, nutella);
    expect(find.textContaining('звонить 103'), findsOneWidget);
    expect(find.textContaining('не показывать'), findsNothing);
    await t.tap(find.byType(BackButton));
    await settle(t);
    await tapText(t, 'Журнал');
    expect(find.text('Проверено продуктов: 1'), findsOneWidget);
    expect(find.text('Нельзя: 1'), findsOneWidget);
  });

  testWidgets('семья: создать, изменить, удалить', (t) async {
    family = FakeFamily();
    await start(t);
    await tapText(t, 'Семья');
    await tapText(t, 'Добавить человека');
    await t.enterText(find.widgetWithText(TextFormField, 'Имя'), 'Тимур');
    await tapText(t, 'Рыба');
    final note = find.widgetWithText(TextFormField, 'Что делать при реакции');
    await t.ensureVisible(note);
    await t.enterText(note, 'звонить 103');
    final sugar = find.widgetWithText(TextFormField, 'Сахар');
    await t.ensureVisible(sugar);
    await t.enterText(sugar, '500');
    await scrollAndTap(t, 'Сохранить');
    expect(find.text('Число от 0 до 100'), findsOneWidget);
    await t.enterText(sugar, '12,5');
    await scrollAndTap(t, 'Сохранить');
    expect(family.data.value.single.allergens, {Allergen.fish});
    expect(family.data.value.single.limits, {Nutrient.sugar: 12.5});
    expect(find.text('Рыба · Сахар ≤ 12,5 г'), findsOneWidget);

    await tapText(t, 'Тимур');
    await t.enterText(find.widgetWithText(TextFormField, 'Имя'), 'Тимур Б.');
    await scrollAndTap(t, 'Сохранить');
    expect(family.data.value.single.name, 'Тимур Б.');
    expect(family.data.value.single.note, 'звонить 103');

    await tapText(t, 'Тимур Б.');
    await t.tap(find.byTooltip('Удалить'));
    await settle(t);
    await tapText(t, 'Удалить');
    expect(family.data.value, isEmpty);
  });

  testWidgets('язык меняется сразу и сохраняется', (t) async {
    await start(t);
    await tapText(t, 'Профиль');
    await t.ensureVisible(find.text('Қазақша'));
    await tapText(t, 'Қазақша');
    expect(find.text('Отбасы'), findsWidgets);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('language'), 'kk');
  });

  testWidgets('настройки восстанавливаются при запуске', (t) async {
    await start(t, prefs: {'language': 'en', 'theme': 'dark'});
    expect(find.text('Point at a barcode'), findsOneWidget);
    final app = t.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('push: подсказка в приложении и переход по нажатию', (t) async {
    await start(t);
    push.foreground.add(const PushMessage(title: 'Тест', barcode: nutella));
    await settle(t);
    expect(find.text('Тест'), findsOneWidget);
    await tapText(t, 'Открыть');
    expect(find.text('Нельзя'), findsOneWidget);
  });

  testWidgets('push из фона открывает продукт, чужой мусор — нет', (t) async {
    await start(t);
    push.opened.add(const PushMessage(barcode: '../../x'));
    await settle(t);
    expect(find.text('Наведите на штрихкод'), findsOneWidget);
    push.opened.add(const PushMessage(barcode: nutella));
    await settle(t);
    expect(find.text('Нельзя'), findsOneWidget);
  });

  testWidgets('профиль сохраняется, выход возвращает на вход', (t) async {
    await start(t);
    await tapText(t, 'Профиль');
    await t.enterText(find.widgetWithText(TextFormField, 'Имя'), 'Бека');
    await t.enterText(find.widgetWithText(TextFormField, 'Город'), 'Алматы');
    await tapText(t, 'Сохранить');
    expect(profile.data.value.city, 'Алматы');
    expect(find.text('Сохранено'), findsOneWidget);
    // Подсказка внизу закрывает кнопку выхода, ждём, пока она уйдёт.
    await t.pump(const Duration(seconds: 5));
    await settle(t);
    expect(find.text('Сохранено'), findsNothing);
    await scrollAndTap(t, 'Выйти из аккаунта');
    expect(find.text('Войти'), findsOneWidget);
    expect(push.started, isFalse);
  });
}
