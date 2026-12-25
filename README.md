# Quramy

Мобильное приложение проверяет продукт по штрихкоду: нет ли в нём аллергенов и
подходит ли он под личные нормы БЖУ каждого члена семьи. «Құрамы» по-казахски значит «состав».

**Автор:** Аскар Бекарыс, группа 23.314 DM

| Вердикт | Нет данных | Семья | Журнал |
|---|---|---|---|
| ![Вердикт](docs/screens/result.png) | ![Нет данных](docs/screens/nodata.jpg) | ![Семья](docs/screens/family.png) | ![Журнал](docs/screens/history.png) |

## Что умеет

- Регистрация и вход по email и паролю, сохранение сессии, выход.
- Сканирует штрихкод камерой или принимает цифры вручную.
- Получает состав из Open Food Facts и сравнивает его с аллергиями каждого человека.
- Сравнивает калории, белки, жиры, углеводы, сахар и соль на 100 г с личными
  нормами и сам решает, подходит ли продукт.
- Если продукт опасен, показывает заметку, что делать при реакции.
- Хранит членов семьи: создать, посмотреть, изменить, удалить.
- Ведёт журнал проверок с фильтром «Только опасные».
- Если состава нет в базе, пишет «Нет данных» и даёт отметить аллергены с упаковки.
- Push-уведомление открывает карточку продукта.
- Языки: қазақша, русский, English. Светлая и тёмная тема.

## Технологии

Flutter/Dart, flutter_bloc (Cubit), Firebase Authentication, Cloud Firestore,
Firebase Cloud Messaging, Dio + Retrofit, SharedPreferences,
flutter_localizations + intl, mobile_scanner.

## Структура

```
lib/
  bloc/          состояния: auth, family, product, history, profile, settings
  models/        сущности и ответ API (product_dto)
  repositories/  доступ к данным для cubit
  services/      Open Food Facts, Firestore, FCM, SharedPreferences
  screens/       экраны
  widgets/       общие виджеты
  utils/         проверка аллергенов, ошибки, тема, валидаторы
  l10n/          переводы kk, ru, en
```

Экран → Cubit → Repository → Service. Любая ошибка превращается в `AppFailure`
в одном месте: `lib/utils/app_failure.dart`.

Firestore:

```
users/{uid}                 name, city, phone, fcmToken
users/{uid}/family/{id}     name, emoji, allergens[], limits{}, note
users/{uid}/products/{код}  name, brand, imageUrl, contains[], traces[], nutrients{}
users/{uid}/checks/{id}     barcode, productName, level, checkedAt
```

## Запуск

Нужны Flutter 3.50+, Java 17 и Android SDK 36.

1. `flutter pub get`
2. Создайте проект в [консоли Firebase](https://console.firebase.google.com) и
   добавьте Android-приложение с именем пакета `app.quramy`.
3. Скачайте `google-services.json` и положите в `android/app/`.
   В репозиторий файл не попадает.
4. Включите Authentication → Email/Password и создайте базу Firestore.
5. Опубликуйте правила из `firestore.rules`.
6. `flutter run`

Просмотр без Firebase, с данными в памяти: `flutter run -t test/preview/main.dart`

Если менялись `food_api.dart` или `product_dto.dart`:
`dart run build_runner build`

## Проверка push

Консоль Firebase → Messaging → новое уведомление. В дополнительных данных
укажите ключ `barcode` и значение, например `3017620422003`. Нажатие на
уведомление откроет этот продукт.

## API

[Open Food Facts](https://openfoodfacts.github.io/openfoodfacts-server/api/):
`GET /api/v2/product/{barcode}`, ключ не нужен. База открыта по лицензии ODbL,
фотографии — CC BY-SA.

## Тесты

`flutter test`: 34 теста логики и сценариев. Firebase в них заменён копией в памяти.

## Известные ограничения

- Казахстанских товаров в базе мало, состав заполнен не у всех.
- Состав мог измениться. Приложение помогает, но не заменяет чтение упаковки и врача.
- Фраза «без глютена» в тексте состава тоже считается находкой глютена.
- Нормы считаются на 100 г, а не на съеденную порцию или за день.
- Журнал показывает последние 100 проверок.
- iOS-версия не собиралась и не проверялась.
