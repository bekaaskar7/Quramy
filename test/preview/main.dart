import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:quramy/app.dart';
import 'package:quramy/services/food_api.dart';
import 'package:quramy/services/prefs_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes.dart';
import 'demo.dart';

/// Просмотр в браузере без Firebase: данные в памяти, Open Food Facts настоящий.
/// flutter build web -t test/preview/main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // ?slow=10 замедляет анимации, чтобы снять плавные кадры для видео.
  timeDilation = double.tryParse(Uri.base.queryParameters['slow'] ?? '') ?? 1;
  runApp(
    QuramyApp(
      auth: FakeAuth(),
      profile: FakeProfile(),
      family: FakeFamily(demoFamily),
      history: FakeHistory(demoHistory),
      products: FakeProducts(api: FoodApi(createDio())),
      push: FakePush(),
      prefs: PrefsService(await SharedPreferences.getInstance()),
    ),
  );
}
