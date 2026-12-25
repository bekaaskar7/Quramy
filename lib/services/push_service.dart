// Новый способ (register) выдаёт не токен, а FID, и требует отдельной
// настройки. Для отправки из консоли Firebase нужен именно токен.
// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'user_store.dart';

class PushMessage {
  const PushMessage({this.title = '', this.body = '', this.barcode});

  final String title;
  final String body;

  /// Поле data.barcode: какой продукт открыть по нажатию.
  final String? barcode;

  factory PushMessage.fromRemote(RemoteMessage m) => PushMessage(
        title: m.notification?.title ?? '',
        body: m.notification?.body ?? '',
        barcode: m.data['barcode'] as String?,
      );
}

class PushService {
  PushService(this._messaging, this._store);

  final FirebaseMessaging _messaging;
  final UserStore _store;
  StreamSubscription<String>? _tokenSub;

  /// Приложение открыто: система сама уведомление не покажет.
  Stream<PushMessage> get onForeground =>
      FirebaseMessaging.onMessage.map(PushMessage.fromRemote);

  /// Нажали на уведомление, когда приложение было в фоне.
  Stream<PushMessage> get onOpened =>
      FirebaseMessaging.onMessageOpenedApp.map(PushMessage.fromRemote);

  /// Нажали на уведомление, когда приложение было закрыто.
  Future<PushMessage?> initialMessage() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : PushMessage.fromRemote(message);
  }

  /// Завершается, когда пользователь ответил на запрос. Токен сохраняем следом.
  Future<void> start() async {
    // Без push приложение остаётся рабочим, поэтому ошибку только пишем в лог.
    try {
      await _messaging.requestPermission();
    } catch (e, s) {
      _log(e, s);
    }
    unawaited(_syncToken());
  }

  Future<void> _syncToken() async {
    try {
      _tokenSub ??= _messaging.onTokenRefresh.listen(
        (token) => _save(token).catchError(_log),
      );
      final token = await _messaging.getToken();
      if (token != null) await _save(token);
    } catch (e, s) {
      _log(e, s);
    }
  }

  /// После выхода чужие уведомления на этот телефон приходить не должны.
  Future<void> stop() async {
    await _tokenSub?.cancel();
    _tokenSub = null;
    try {
      await _messaging.deleteToken().timeout(const Duration(seconds: 5));
    } catch (e, s) {
      _log(e, s);
    }
  }

  Future<void> _save(String token) async =>
      _store.user.set({'fcmToken': token}, SetOptions(merge: true));

  static void _log(Object e, StackTrace s) =>
      log('push', name: 'quramy', error: e, stackTrace: s);
}
