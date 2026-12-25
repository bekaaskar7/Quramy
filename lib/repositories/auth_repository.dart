import 'package:firebase_auth/firebase_auth.dart';

import '../utils/app_failure.dart';

class AuthRepository {
  const AuthRepository(this._auth);

  final FirebaseAuth _auth;

  /// Email вошедшего пользователя или null. Firebase сам хранит сессию.
  Stream<String?> get emailChanges =>
      _auth.authStateChanges().map((user) => user?.email);

  Future<void> signIn(String email, String password) => guard(
        () => _auth.signInWithEmailAndPassword(email: email, password: password),
      );

  Future<void> register(String email, String password) => guard(
        () => _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        ),
      );

  Future<void> signOut() => guard(_auth.signOut);
}
