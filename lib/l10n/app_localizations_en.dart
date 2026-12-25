// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTagline => 'Ingredients your whole family can trust';

  @override
  String get tabScan => 'Scan';

  @override
  String get tabFamily => 'Family';

  @override
  String get tabHistory => 'History';

  @override
  String get tabProfile => 'Profile';

  @override
  String get signIn => 'Sign in';

  @override
  String get register => 'Create account';

  @override
  String get toRegister => 'No account? Create one';

  @override
  String get toSignIn => 'Have an account? Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get name => 'Name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get city => 'City';

  @override
  String get phone => 'Phone';

  @override
  String get errRequired => 'Fill in this field';

  @override
  String get errEmail => 'Check the email address';

  @override
  String get errPassword => 'At least 6 characters';

  @override
  String get errBarcode => 'Check the digits: this is not a valid barcode';

  @override
  String get scanTitle => 'Point at a barcode';

  @override
  String get scanManual => 'Enter the digits';

  @override
  String get barcode => 'Barcode';

  @override
  String get check => 'Check';

  @override
  String get cameraOff =>
      'Camera is unavailable. Allow access in phone settings or enter the barcode digits.';

  @override
  String get loading => 'Reading the ingredients';

  @override
  String get retry => 'Try again';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get open => 'Open';

  @override
  String get familyEmpty =>
      'Add the first person and mark what they must avoid';

  @override
  String get addMember => 'Add a person';

  @override
  String get editMember => 'Edit';

  @override
  String deleteMember(String name) {
    return 'Delete $name? This cannot be undone.';
  }

  @override
  String get mustAvoid => 'Must avoid';

  @override
  String get noAllergies => 'No restrictions';

  @override
  String get historyEmpty => 'Checked products will appear here';

  @override
  String get historyNoDanger => 'No dangerous products so far';

  @override
  String get onlyDanger => 'Dangerous only';

  @override
  String get unnamedProduct => 'Unnamed product';

  @override
  String get notFoundTitle => 'This product is not in the database';

  @override
  String get notFoundBody =>
      'Read the label and mark the allergens yourself. We will remember them.';

  @override
  String get enterComposition => 'Mark allergens from the label';

  @override
  String get productName => 'Product name';

  @override
  String get containsLabel => 'Contains';

  @override
  String get tracesLabel => 'May contain traces';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get fromLabel => 'Marked by you from the label';

  @override
  String get fromBase =>
      'Data: Open Food Facts. Recipes change, so check the label.';

  @override
  String get nobodyTitle => 'Who are we checking for?';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settings => 'Settings';

  @override
  String verdictTitle(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'danger': 'Not safe',
      'traces': 'Careful',
      'limit': 'Over limit',
      'unknown': 'No data',
      'other': 'OK',
    });
    return '$_temp0';
  }

  @override
  String verdictBody(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'danger': 'Contains',
      'traces': 'May contain traces of',
      'limit': 'Over the limit',
      'unknown': 'The database lacks data on this product',
      'other': 'Nothing from the list was found',
    });
    return '$_temp0';
  }

  @override
  String allergen(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'milk': 'Milk',
      'nuts': 'Nuts',
      'peanuts': 'Peanuts',
      'gluten': 'Gluten',
      'eggs': 'Eggs',
      'soybeans': 'Soy',
      'fish': 'Fish',
      'crustaceans': 'Crustaceans',
      'molluscs': 'Molluscs',
      'sesame': 'Sesame',
      'mustard': 'Mustard',
      'celery': 'Celery',
      'lupin': 'Lupin',
      'other': 'Sulphites',
    });
    return '$_temp0';
  }

  @override
  String failure(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'network': 'No connection. Check the internet and try again.',
      'timeout': 'The server is slow to respond. Try again.',
      'server': 'The server returned an error. Try again later.',
      'tooManyRequests': 'Too many attempts. Wait a minute.',
      'invalidCredentials': 'Wrong email or password.',
      'emailInUse': 'This email is already registered. Sign in.',
      'weakPassword': 'The password is too simple.',
      'invalidEmail': 'Check the email address.',
      'permission': 'No access. Sign in again.',
      'savedOffline': 'No connection. Saved on the phone, will sync later.',
      'other': 'Something went wrong. Try again.',
    });
    return '$_temp0';
  }

  @override
  String get limitsTitle => 'Limits per 100 g';

  @override
  String get limitsHint =>
      'Enter the most you allow. Empty fields are not checked.';

  @override
  String get nutritionTitle => 'Nutrition per 100 g';

  @override
  String errNumber(int max) {
    return 'A number from 0 to $max';
  }

  @override
  String nutrient(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'kcal': 'Calories',
      'protein': 'Protein',
      'fat': 'Fat',
      'carbs': 'Carbs',
      'sugar': 'Sugar',
      'other': 'Salt',
    });
    return '$_temp0';
  }

  @override
  String unit(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {'kcal': 'kcal', 'other': 'g'});
    return '$_temp0';
  }

  @override
  String overLimit(String name, String value, String limit) {
    return '$name: $value, limit $limit';
  }

  @override
  String get note => 'What to do in a reaction';

  @override
  String get noteHint => 'Shown when a product is not safe';

  @override
  String checkedCount(int count) {
    return 'Products checked: $count';
  }
}
