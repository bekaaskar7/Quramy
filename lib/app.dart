import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth_cubit.dart';
import 'bloc/family_cubit.dart';
import 'bloc/history_cubit.dart';
import 'bloc/profile_cubit.dart';
import 'bloc/settings_cubit.dart';
import 'l10n/app_localizations.dart';
import 'repositories/auth_repository.dart';
import 'repositories/family_repository.dart';
import 'repositories/history_repository.dart';
import 'repositories/product_repository.dart';
import 'repositories/profile_repository.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/prefs_service.dart';
import 'services/push_service.dart';
import 'utils/app_theme.dart';

class QuramyApp extends StatelessWidget {
  const QuramyApp({
    super.key,
    required this.auth,
    required this.profile,
    required this.family,
    required this.history,
    required this.products,
    required this.push,
    required this.prefs,
  });

  final AuthRepository auth;
  final ProfileRepository profile;
  final FamilyRepository family;
  final HistoryRepository history;
  final ProductRepository products;
  final PushService push;
  final PrefsService prefs;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: family),
          RepositoryProvider.value(value: history),
          RepositoryProvider.value(value: products),
          RepositoryProvider.value(value: push),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => AuthCubit(auth, profile, push)),
            BlocProvider(create: (_) => SettingsCubit(prefs)),
          ],
          child: BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, settings) => MaterialApp(
              title: 'Quramy',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.theme,
              locale: settings.locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: _Gate(profile),
            ),
          ),
        ),
      );
}

/// Решает, что показать: вход или приложение.
class _Gate extends StatelessWidget {
  const _Gate(this._profile);

  final ProfileRepository _profile;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
        buildWhen: (a, b) => a.status != b.status || a.email != b.email,
        builder: (context, state) => switch (state.status) {
          AuthStatus.unknown => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          AuthStatus.signedOut => const LoginScreen(),
          // Данные живут, пока человек вошёл: другой аккаунт их не увидит.
          AuthStatus.signedIn => MultiBlocProvider(
              key: ValueKey(state.email),
              providers: [
                BlocProvider(
                  create: (c) => FamilyCubit(c.read<FamilyRepository>()),
                ),
                BlocProvider(
                  create: (c) => HistoryCubit(c.read<HistoryRepository>()),
                ),
                BlocProvider(create: (_) => ProfileCubit(_profile)),
              ],
              child: const HomeScreen(),
            ),
        },
      );
}
