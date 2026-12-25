import 'package:shared_preferences/shared_preferences.dart';

/// Настройки, которые живут на телефоне и переживают перезапуск.
class PrefsService {
  const PrefsService(this._prefs);

  final SharedPreferences _prefs;

  String? get language => _prefs.getString('language');
  Future<void> setLanguage(String code) => _prefs.setString('language', code);

  String? get theme => _prefs.getString('theme');
  Future<void> setTheme(String name) => _prefs.setString('theme', name);

  bool get onlyDanger => _prefs.getBool('onlyDanger') ?? false;
  Future<void> setOnlyDanger(bool value) => _prefs.setBool('onlyDanger', value);
}
