import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'repositories/auth_repository.dart';
import 'repositories/family_repository.dart';
import 'repositories/history_repository.dart';
import 'repositories/product_repository.dart';
import 'repositories/profile_repository.dart';
import 'services/food_api.dart';
import 'services/prefs_service.dart';
import 'services/push_service.dart';
import 'services/user_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Настройки берутся из android/app/google-services.json.
  await Firebase.initializeApp();

  final auth = FirebaseAuth.instance;
  final store = UserStore(auth, FirebaseFirestore.instance);
  runApp(
    QuramyApp(
      auth: AuthRepository(auth),
      profile: ProfileRepository(store),
      family: FamilyRepository(store),
      history: HistoryRepository(store),
      products: ProductRepository(FoodApi(createDio()), store),
      push: PushService(FirebaseMessaging.instance, store),
      prefs: PrefsService(await SharedPreferences.getInstance()),
    ),
  );
}
