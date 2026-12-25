// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get appTagline => 'Бүкіл отбасыға түсінікті құрам';

  @override
  String get tabScan => 'Скан';

  @override
  String get tabFamily => 'Отбасы';

  @override
  String get tabHistory => 'Журнал';

  @override
  String get tabProfile => 'Профиль';

  @override
  String get signIn => 'Кіру';

  @override
  String get register => 'Аккаунт ашу';

  @override
  String get toRegister => 'Аккаунт жоқ па? Ашу';

  @override
  String get toSignIn => 'Аккаунт бар ма? Кіру';

  @override
  String get signOut => 'Аккаунттан шығу';

  @override
  String get name => 'Аты';

  @override
  String get email => 'Email';

  @override
  String get password => 'Құпиясөз';

  @override
  String get showPassword => 'Құпиясөзді көрсету';

  @override
  String get city => 'Қала';

  @override
  String get phone => 'Телефон';

  @override
  String get errRequired => 'Бұл өрісті толтырыңыз';

  @override
  String get errEmail => 'Пошта мекенжайын тексеріңіз';

  @override
  String get errPassword => 'Кемінде 6 таңба';

  @override
  String get errBarcode => 'Сандарды тексеріңіз: мұндай штрихкод болмайды';

  @override
  String get scanTitle => 'Штрихкодқа бағыттаңыз';

  @override
  String get scanManual => 'Сандарын енгізіңіз';

  @override
  String get barcode => 'Штрихкод';

  @override
  String get check => 'Тексеру';

  @override
  String get cameraOff =>
      'Камера қолжетімсіз. Телефон баптауларында рұқсат беріңіз немесе штрихкод сандарын енгізіңіз.';

  @override
  String get loading => 'Құрамын оқып жатырмыз';

  @override
  String get retry => 'Қайталау';

  @override
  String get save => 'Сақтау';

  @override
  String get saved => 'Сақталды';

  @override
  String get delete => 'Жою';

  @override
  String get cancel => 'Бас тарту';

  @override
  String get open => 'Ашу';

  @override
  String get familyEmpty =>
      'Алғашқы адамды қосып, оған не болмайтынын белгілеңіз';

  @override
  String get addMember => 'Адам қосу';

  @override
  String get editMember => 'Өзгерту';

  @override
  String deleteMember(String name) {
    return '$name жойылсын ба? Қайтару мүмкін емес.';
  }

  @override
  String get mustAvoid => 'Не болмайды';

  @override
  String get noAllergies => 'Шектеу белгіленбеген';

  @override
  String get historyEmpty => 'Тексерілген өнімдер осында көрінеді';

  @override
  String get historyNoDanger => 'Қауіпті өнімдер болған жоқ';

  @override
  String get onlyDanger => 'Тек қауіптілері';

  @override
  String get unnamedProduct => 'Атауы жоқ өнім';

  @override
  String get notFoundTitle => 'Бұл өнім базада жоқ';

  @override
  String get notFoundBody =>
      'Қаптамадағы құрамды оқып, аллергендерді өзіңіз белгілеңіз. Біз есте сақтаймыз.';

  @override
  String get enterComposition => 'Қаптамадағы құрамды белгілеу';

  @override
  String get productName => 'Өнім атауы';

  @override
  String get containsLabel => 'Құрамында бар';

  @override
  String get tracesLabel => 'Іздері болуы мүмкін';

  @override
  String get ingredients => 'Құрамы';

  @override
  String get fromLabel => 'Құрамын қаптамадан өзіңіз белгіледіңіз';

  @override
  String get fromBase =>
      'Деректер: Open Food Facts. Құрамы өзгеруі мүмкін, қаптамамен салыстырыңыз.';

  @override
  String get nobodyTitle => 'Кім үшін тексереміз?';

  @override
  String get language => 'Тіл';

  @override
  String get theme => 'Тақырып';

  @override
  String get themeSystem => 'Авто';

  @override
  String get themeLight => 'Жарық';

  @override
  String get themeDark => 'Қараңғы';

  @override
  String get settings => 'Баптаулар';

  @override
  String verdictTitle(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'danger': 'Болмайды',
      'traces': 'Абайлаңыз',
      'limit': 'Жарамайды',
      'unknown': 'Дерек жоқ',
      'other': 'Жарайды',
    });
    return '$_temp0';
  }

  @override
  String verdictBody(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'danger': 'Құрамында бар',
      'traces': 'Іздері болуы мүмкін',
      'limit': 'Нормадан жоғары',
      'unknown': 'Базада бұл өнім туралы дерек жеткіліксіз',
      'other': 'Тізімдегі шектеулер табылмады',
    });
    return '$_temp0';
  }

  @override
  String allergen(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'milk': 'Сүт',
      'nuts': 'Жаңғақ',
      'peanuts': 'Жержаңғақ',
      'gluten': 'Глютен',
      'eggs': 'Жұмыртқа',
      'soybeans': 'Соя',
      'fish': 'Балық',
      'crustaceans': 'Шаянтәрізділер',
      'molluscs': 'Моллюскілер',
      'sesame': 'Күнжіт',
      'mustard': 'Қыша',
      'celery': 'Балдыркөк',
      'lupin': 'Люпин',
      'other': 'Сульфиттер',
    });
    return '$_temp0';
  }

  @override
  String failure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'network': 'Байланыс жоқ. Интернетті тексеріп, қайталаңыз.',
      'timeout': 'Сервер ұзақ жауап бермей тұр. Қайталап көріңіз.',
      'server': 'Сервер қате қайтарды. Сәл кейінірек қайталаңыз.',
      'tooManyRequests': 'Әрекет тым көп. Бір минут күтіңіз.',
      'invalidCredentials': 'Пошта немесе құпиясөз қате.',
      'emailInUse': 'Бұл пошта тіркелген. Кіріңіз.',
      'weakPassword': 'Құпиясөз тым қарапайым.',
      'invalidEmail': 'Пошта мекенжайын тексеріңіз.',
      'permission': 'Рұқсат жоқ. Аккаунтқа қайта кіріңіз.',
      'savedOffline': 'Байланыс жоқ. Телефонда сақталды, кейін жібереміз.',
      'other': 'Бірдеңе дұрыс болмады. Қайталап көріңіз.',
    });
    return '$_temp0';
  }

  @override
  String get limitsTitle => '100 г-ға норма';

  @override
  String get limitsHint =>
      'Ең көбі қанша болатынын көрсетіңіз. Бос өріс тексерілмейді.';

  @override
  String get nutritionTitle => '100 г-дағы тағамдық құндылығы';

  @override
  String errNumber(int max) {
    return '0 мен $max арасындағы сан';
  }

  @override
  String nutrient(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'kcal': 'Калория',
      'protein': 'Ақуыз',
      'fat': 'Май',
      'carbs': 'Көмірсу',
      'sugar': 'Қант',
      'other': 'Тұз',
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
    return '$name: $value, шегі $limit';
  }

  @override
  String get note => 'Реакция болса не істеу керек';

  @override
  String get noteHint => 'Өнім қауіпті болса көрсетеміз';

  @override
  String checkedCount(int count) {
    return 'Тексерілген өнімдер: $count';
  }
}
