import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';

/// Все ошибки приложения. Текст на трёх языках лежит в l10n (ключ failure).
enum AppFailure implements Exception {
  network,
  timeout,
  server,
  tooManyRequests,
  invalidCredentials,
  emailInUse,
  weakPassword,
  invalidEmail,
  permission,
  savedOffline,
  unknown;

  /// Единственное место, где чужие исключения превращаются в наши.
  static AppFailure from(Object error) => switch (error) {
        AppFailure() => error,
        DioException() => _fromDio(error),
        FirebaseException() => _fromFirebase(error.code),
        TimeoutException() => timeout,
        _ => unknown,
      };

  static AppFailure _fromDio(DioException e) => switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout =>
          timeout,
        DioExceptionType.connectionError => network,
        DioExceptionType.badResponse =>
          e.response?.statusCode == 429 ? tooManyRequests : server,
        _ => unknown,
      };

  static AppFailure _fromFirebase(String code) => switch (code) {
        'network-request-failed' || 'unavailable' => network,
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' ||
        'user-disabled' =>
          invalidCredentials,
        'email-already-in-use' => emailInUse,
        'weak-password' => weakPassword,
        'invalid-email' => invalidEmail,
        'too-many-requests' => tooManyRequests,
        'permission-denied' || 'unauthenticated' => permission,
        _ => unknown,
      };
}

/// Выполняет [action] и превращает любую ошибку в [AppFailure].
Future<T> guard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } catch (e) {
    throw AppFailure.from(e);
  }
}
