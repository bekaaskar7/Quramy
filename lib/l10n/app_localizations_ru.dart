// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTagline => 'Состав, понятный всей семье';

  @override
  String get tabScan => 'Скан';

  @override
  String get tabFamily => 'Семья';

  @override
  String get tabHistory => 'Журнал';

  @override
  String get tabProfile => 'Профиль';

  @override
  String get signIn => 'Войти';

  @override
  String get register => 'Создать аккаунт';

  @override
  String get toRegister => 'Нет аккаунта? Создать';

  @override
  String get toSignIn => 'Уже есть аккаунт? Войти';

  @override
  String get signOut => 'Выйти из аккаунта';

  @override
  String get name => 'Имя';

  @override
  String get email => 'Email';

  @override
  String get password => 'Пароль';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get city => 'Город';

  @override
  String get phone => 'Телефон';

  @override
  String get errRequired => 'Заполните это поле';

  @override
  String get errEmail => 'Проверьте адрес почты';

  @override
  String get errPassword => 'Не меньше 6 символов';

  @override
  String get errBarcode => 'Проверьте цифры: такого штрихкода не бывает';

  @override
  String get scanTitle => 'Наведите на штрихкод';

  @override
  String get scanManual => 'Введите цифры';

  @override
  String get barcode => 'Штрихкод';

  @override
  String get check => 'Проверить';

  @override
  String get cameraOff =>
      'Камера недоступна. Разрешите доступ в настройках телефона или введите цифры штрихкода.';

  @override
  String get loading => 'Читаем состав';

  @override
  String get retry => 'Повторить';

  @override
  String get save => 'Сохранить';

  @override
  String get saved => 'Сохранено';

  @override
  String get delete => 'Удалить';

  @override
  String get cancel => 'Отмена';

  @override
  String get open => 'Открыть';

  @override
  String get familyEmpty =>
      'Добавьте первого человека и отметьте, что ему нельзя';

  @override
  String get addMember => 'Добавить человека';

  @override
  String get editMember => 'Изменить';

  @override
  String deleteMember(String name) {
    return 'Удалить $name? Это нельзя отменить.';
  }

  @override
  String get mustAvoid => 'Что нельзя';

  @override
  String get noAllergies => 'Запретов не отмечено';

  @override
  String get historyEmpty => 'Здесь появятся проверенные продукты';

  @override
  String get historyNoDanger => 'Опасных продуктов не было';

  @override
  String get onlyDanger => 'Только опасные';

  @override
  String get unnamedProduct => 'Продукт без названия';

  @override
  String get notFoundTitle => 'Этого продукта нет в базе';

  @override
  String get notFoundBody =>
      'Прочитайте состав на упаковке и отметьте аллергены сами. Мы запомним.';

  @override
  String get enterComposition => 'Отметить состав с упаковки';

  @override
  String get productName => 'Название продукта';

  @override
  String get containsLabel => 'Есть в составе';

  @override
  String get tracesLabel => 'Может содержать следы';

  @override
  String get ingredients => 'Состав';

  @override
  String get fromLabel => 'Состав отмечен вами с упаковки';

  @override
  String get fromBase =>
      'Данные: Open Food Facts. Состав могли изменить, сверяйтесь с упаковкой.';

  @override
  String get nobodyTitle => 'Для кого проверяем?';

  @override
  String get language => 'Язык';

  @override
  String get theme => 'Тема';

  @override
  String get themeSystem => 'Авто';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get settings => 'Настройки';

  @override
  String verdictTitle(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'danger': 'Нельзя',
      'traces': 'Осторожно',
      'limit': 'Не подходит',
      'unknown': 'Нет данных',
      'other': 'Подходит',
    });
    return '$_temp0';
  }

  @override
  String verdictBody(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'danger': 'Есть в составе',
      'traces': 'Возможны следы',
      'limit': 'Выше нормы',
      'unknown': 'В базе не хватает данных об этом продукте',
      'other': 'Запретов из списка не нашли',
    });
    return '$_temp0';
  }

  @override
  String allergen(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'milk': 'Молоко',
      'nuts': 'Орехи',
      'peanuts': 'Арахис',
      'gluten': 'Глютен',
      'eggs': 'Яйца',
      'soybeans': 'Соя',
      'fish': 'Рыба',
      'crustaceans': 'Ракообразные',
      'molluscs': 'Моллюски',
      'sesame': 'Кунжут',
      'mustard': 'Горчица',
      'celery': 'Сельдерей',
      'lupin': 'Люпин',
      'other': 'Сульфиты',
    });
    return '$_temp0';
  }

  @override
  String failure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'network': 'Нет связи. Проверьте интернет и повторите.',
      'timeout': 'Сервер долго не отвечает. Повторите ещё раз.',
      'server': 'Сервер ответил ошибкой. Повторите чуть позже.',
      'tooManyRequests': 'Слишком много попыток. Подождите минуту.',
      'invalidCredentials': 'Неверная почта или пароль.',
      'emailInUse': 'Эта почта уже зарегистрирована. Войдите.',
      'weakPassword': 'Слишком простой пароль.',
      'invalidEmail': 'Проверьте адрес почты.',
      'permission': 'Нет доступа. Войдите в аккаунт заново.',
      'savedOffline': 'Нет связи. Сохранили на телефоне, отправим позже.',
      'other': 'Что-то пошло не так. Повторите ещё раз.',
    });
    return '$_temp0';
  }

  @override
  String get limitsTitle => 'Нормы на 100 г';

  @override
  String get limitsHint =>
      'Укажите, сколько можно самое большее. Пустое поле не проверяем.';

  @override
  String get nutritionTitle => 'Пищевая ценность на 100 г';

  @override
  String errNumber(int max) {
    return 'Число от 0 до $max';
  }

  @override
  String nutrient(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'kcal': 'Калории',
      'protein': 'Белки',
      'fat': 'Жиры',
      'carbs': 'Углеводы',
      'sugar': 'Сахар',
      'other': 'Соль',
    });
    return '$_temp0';
  }

  @override
  String unit(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {'kcal': 'ккал', 'other': 'г'});
    return '$_temp0';
  }

  @override
  String overLimit(String name, String value, String limit) {
    return '$name: $value, можно до $limit';
  }

  @override
  String get note => 'Что делать при реакции';

  @override
  String get noteHint => 'Покажем, если продукт опасен';

  @override
  String checkedCount(int count) {
    return 'Проверено продуктов: $count';
  }
}
