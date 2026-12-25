import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/prefs_service.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.locale,
    this.theme = ThemeMode.system,
    this.onlyDanger = false,
  });

  /// null — язык телефона.
  final Locale? locale;
  final ThemeMode theme;

  /// Фильтр журнала: показывать только опасное.
  final bool onlyDanger;

  SettingsState copyWith({Locale? locale, ThemeMode? theme, bool? onlyDanger}) =>
      SettingsState(
        locale: locale ?? this.locale,
        theme: theme ?? this.theme,
        onlyDanger: onlyDanger ?? this.onlyDanger,
      );

  @override
  List<Object?> get props => [locale, theme, onlyDanger];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._prefs)
      : super(
          SettingsState(
            locale: _prefs.language == null ? null : Locale(_prefs.language!),
            theme: ThemeMode.values.asNameMap()[_prefs.theme] ??
                ThemeMode.system,
            onlyDanger: _prefs.onlyDanger,
          ),
        );

  final PrefsService _prefs;

  Future<void> setLanguage(String code) {
    emit(state.copyWith(locale: Locale(code)));
    return _prefs.setLanguage(code);
  }

  Future<void> setTheme(ThemeMode theme) {
    emit(state.copyWith(theme: theme));
    return _prefs.setTheme(theme.name);
  }

  Future<void> setOnlyDanger(bool value) {
    emit(state.copyWith(onlyDanger: value));
    return _prefs.setOnlyDanger(value);
  }
}
