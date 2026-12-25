import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @appTagline.
  ///
  /// In ru, this message translates to:
  /// **'Состав, понятный всей семье'**
  String get appTagline;

  /// No description provided for @tabScan.
  ///
  /// In ru, this message translates to:
  /// **'Скан'**
  String get tabScan;

  /// No description provided for @tabFamily.
  ///
  /// In ru, this message translates to:
  /// **'Семья'**
  String get tabFamily;

  /// No description provided for @tabHistory.
  ///
  /// In ru, this message translates to:
  /// **'Журнал'**
  String get tabHistory;

  /// No description provided for @tabProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get tabProfile;

  /// No description provided for @signIn.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get signIn;

  /// No description provided for @register.
  ///
  /// In ru, this message translates to:
  /// **'Создать аккаунт'**
  String get register;

  /// No description provided for @toRegister.
  ///
  /// In ru, this message translates to:
  /// **'Нет аккаунта? Создать'**
  String get toRegister;

  /// No description provided for @toSignIn.
  ///
  /// In ru, this message translates to:
  /// **'Уже есть аккаунт? Войти'**
  String get toSignIn;

  /// No description provided for @signOut.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта'**
  String get signOut;

  /// No description provided for @name.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get name;

  /// No description provided for @email.
  ///
  /// In ru, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In ru, this message translates to:
  /// **'Показать пароль'**
  String get showPassword;

  /// No description provided for @city.
  ///
  /// In ru, this message translates to:
  /// **'Город'**
  String get city;

  /// No description provided for @phone.
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get phone;

  /// No description provided for @errRequired.
  ///
  /// In ru, this message translates to:
  /// **'Заполните это поле'**
  String get errRequired;

  /// No description provided for @errEmail.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте адрес почты'**
  String get errEmail;

  /// No description provided for @errPassword.
  ///
  /// In ru, this message translates to:
  /// **'Не меньше 6 символов'**
  String get errPassword;

  /// No description provided for @errBarcode.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте цифры: такого штрихкода не бывает'**
  String get errBarcode;

  /// No description provided for @scanTitle.
  ///
  /// In ru, this message translates to:
  /// **'Наведите на штрихкод'**
  String get scanTitle;

  /// No description provided for @scanManual.
  ///
  /// In ru, this message translates to:
  /// **'Введите цифры'**
  String get scanManual;

  /// No description provided for @barcode.
  ///
  /// In ru, this message translates to:
  /// **'Штрихкод'**
  String get barcode;

  /// No description provided for @check.
  ///
  /// In ru, this message translates to:
  /// **'Проверить'**
  String get check;

  /// No description provided for @cameraOff.
  ///
  /// In ru, this message translates to:
  /// **'Камера недоступна. Разрешите доступ в настройках телефона или введите цифры штрихкода.'**
  String get cameraOff;

  /// No description provided for @loading.
  ///
  /// In ru, this message translates to:
  /// **'Читаем состав'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In ru, this message translates to:
  /// **'Сохранено'**
  String get saved;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @open.
  ///
  /// In ru, this message translates to:
  /// **'Открыть'**
  String get open;

  /// No description provided for @familyEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте первого человека и отметьте, что ему нельзя'**
  String get familyEmpty;

  /// No description provided for @addMember.
  ///
  /// In ru, this message translates to:
  /// **'Добавить человека'**
  String get addMember;

  /// No description provided for @editMember.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get editMember;

  /// No description provided for @deleteMember.
  ///
  /// In ru, this message translates to:
  /// **'Удалить {name}? Это нельзя отменить.'**
  String deleteMember(String name);

  /// No description provided for @mustAvoid.
  ///
  /// In ru, this message translates to:
  /// **'Что нельзя'**
  String get mustAvoid;

  /// No description provided for @noAllergies.
  ///
  /// In ru, this message translates to:
  /// **'Запретов не отмечено'**
  String get noAllergies;

  /// No description provided for @historyEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся проверенные продукты'**
  String get historyEmpty;

  /// No description provided for @historyNoDanger.
  ///
  /// In ru, this message translates to:
  /// **'Опасных продуктов не было'**
  String get historyNoDanger;

  /// No description provided for @onlyDanger.
  ///
  /// In ru, this message translates to:
  /// **'Только опасные'**
  String get onlyDanger;

  /// No description provided for @unnamedProduct.
  ///
  /// In ru, this message translates to:
  /// **'Продукт без названия'**
  String get unnamedProduct;

  /// No description provided for @notFoundTitle.
  ///
  /// In ru, this message translates to:
  /// **'Этого продукта нет в базе'**
  String get notFoundTitle;

  /// No description provided for @notFoundBody.
  ///
  /// In ru, this message translates to:
  /// **'Прочитайте состав на упаковке и отметьте аллергены сами. Мы запомним.'**
  String get notFoundBody;

  /// No description provided for @enterComposition.
  ///
  /// In ru, this message translates to:
  /// **'Отметить состав с упаковки'**
  String get enterComposition;

  /// No description provided for @productName.
  ///
  /// In ru, this message translates to:
  /// **'Название продукта'**
  String get productName;

  /// No description provided for @containsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Есть в составе'**
  String get containsLabel;

  /// No description provided for @tracesLabel.
  ///
  /// In ru, this message translates to:
  /// **'Может содержать следы'**
  String get tracesLabel;

  /// No description provided for @ingredients.
  ///
  /// In ru, this message translates to:
  /// **'Состав'**
  String get ingredients;

  /// No description provided for @fromLabel.
  ///
  /// In ru, this message translates to:
  /// **'Состав отмечен вами с упаковки'**
  String get fromLabel;

  /// No description provided for @fromBase.
  ///
  /// In ru, this message translates to:
  /// **'Данные: Open Food Facts. Состав могли изменить, сверяйтесь с упаковкой.'**
  String get fromBase;

  /// No description provided for @nobodyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Для кого проверяем?'**
  String get nobodyTitle;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In ru, this message translates to:
  /// **'Авто'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get themeDark;

  /// No description provided for @settings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settings;

  /// No description provided for @verdictTitle.
  ///
  /// In ru, this message translates to:
  /// **'{level, select, danger{Нельзя} traces{Осторожно} limit{Не подходит} unknown{Нет данных} other{Подходит}}'**
  String verdictTitle(String level);

  /// No description provided for @verdictBody.
  ///
  /// In ru, this message translates to:
  /// **'{level, select, danger{Есть в составе} traces{Возможны следы} limit{Выше нормы} unknown{В базе не хватает данных об этом продукте} other{Запретов из списка не нашли}}'**
  String verdictBody(String level);

  /// No description provided for @allergen.
  ///
  /// In ru, this message translates to:
  /// **'{key, select, milk{Молоко} nuts{Орехи} peanuts{Арахис} gluten{Глютен} eggs{Яйца} soybeans{Соя} fish{Рыба} crustaceans{Ракообразные} molluscs{Моллюски} sesame{Кунжут} mustard{Горчица} celery{Сельдерей} lupin{Люпин} other{Сульфиты}}'**
  String allergen(String key);

  /// No description provided for @failure.
  ///
  /// In ru, this message translates to:
  /// **'{code, select, network{Нет связи. Проверьте интернет и повторите.} timeout{Сервер долго не отвечает. Повторите ещё раз.} server{Сервер ответил ошибкой. Повторите чуть позже.} tooManyRequests{Слишком много попыток. Подождите минуту.} invalidCredentials{Неверная почта или пароль.} emailInUse{Эта почта уже зарегистрирована. Войдите.} weakPassword{Слишком простой пароль.} invalidEmail{Проверьте адрес почты.} permission{Нет доступа. Войдите в аккаунт заново.} savedOffline{Нет связи. Сохранили на телефоне, отправим позже.} other{Что-то пошло не так. Повторите ещё раз.}}'**
  String failure(String code);

  /// No description provided for @limitsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нормы на 100 г'**
  String get limitsTitle;

  /// No description provided for @limitsHint.
  ///
  /// In ru, this message translates to:
  /// **'Укажите, сколько можно самое большее. Пустое поле не проверяем.'**
  String get limitsHint;

  /// No description provided for @nutritionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пищевая ценность на 100 г'**
  String get nutritionTitle;

  /// No description provided for @errNumber.
  ///
  /// In ru, this message translates to:
  /// **'Число от 0 до {max}'**
  String errNumber(int max);

  /// No description provided for @nutrient.
  ///
  /// In ru, this message translates to:
  /// **'{key, select, kcal{Калории} protein{Белки} fat{Жиры} carbs{Углеводы} sugar{Сахар} other{Соль}}'**
  String nutrient(String key);

  /// No description provided for @unit.
  ///
  /// In ru, this message translates to:
  /// **'{key, select, kcal{ккал} other{г}}'**
  String unit(String key);

  /// No description provided for @overLimit.
  ///
  /// In ru, this message translates to:
  /// **'{name}: {value}, можно до {limit}'**
  String overLimit(String name, String value, String limit);

  /// No description provided for @note.
  ///
  /// In ru, this message translates to:
  /// **'Что делать при реакции'**
  String get note;

  /// No description provided for @noteHint.
  ///
  /// In ru, this message translates to:
  /// **'Покажем, если продукт опасен'**
  String get noteHint;

  /// No description provided for @checkedCount.
  ///
  /// In ru, this message translates to:
  /// **'Проверено продуктов: {count}'**
  String checkedCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'kk':
      return AppLocalizationsKk();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
