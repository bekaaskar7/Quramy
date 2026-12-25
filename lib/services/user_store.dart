import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../utils/app_failure.dart';

typedef Json = Map<String, dynamic>;

/// Доступ к данным текущего пользователя: users/{uid}/...
class UserStore {
  const UserStore(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  DocumentReference<Json> get user {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw AppFailure.permission;
    return _db.collection('users').doc(uid);
  }

  CollectionReference<Json> collection(String name) => user.collection(name);

  /// Без сети Firestore отдаёт пустой кэш. Это «не знаем», а не «пусто».
  static List<T> _read<T>(
    QuerySnapshot<Json> snapshot,
    T Function(String id, Json data) parse,
  ) {
    if (snapshot.docs.isEmpty && snapshot.metadata.isFromCache) {
      throw AppFailure.network;
    }
    return [for (final d in snapshot.docs) parse(d.id, d.data())];
  }

  static Stream<List<T>> watch<T>(
    Query<Json> query,
    T Function(String id, Json data) parse,
  ) =>
      // Без includeMetadataChanges сервер не сообщит, что список и правда пуст.
      trusted(
        query.snapshots(includeMetadataChanges: true),
        (s) => s.docs.isEmpty && s.metadata.isFromCache,
      ).map((s) => [for (final d in s.docs) parse(d.id, d.data())]);

  /// Пропускает сомнительные ответы, пока не придёт первый надёжный.
  /// Не дождались за [wait] — считаем, что связи нет, но слушаем дальше.
  static Stream<S> trusted<S>(
    Stream<S> source,
    bool Function(S value) doubtful, {
    Duration wait = const Duration(seconds: 8),
  }) {
    final out = StreamController<S>();
    StreamSubscription<S>? sub;
    Timer? timer;
    var known = false;
    out
      ..onListen = () {
        timer = Timer(wait, () => out.addError(AppFailure.network));
        sub = source.listen(
          (value) {
            if (!known && doubtful(value)) return;
            known = true;
            timer?.cancel();
            out.add(value);
          },
          onError: (Object e, StackTrace s) {
            timer?.cancel();
            out.addError(e, s);
          },
        );
      }
      ..onCancel = () {
        timer?.cancel();
        return sub?.cancel();
      };
    return out.stream;
  }

  static Future<List<T>> getAll<T>(
    Query<Json> query,
    T Function(String id, Json data) parse,
  ) =>
      guard(() async => _read(await query.get(), parse));

  /// Без сети Firestore ждёт сервер бесконечно, хотя запись уже в очереди
  /// на телефоне. Через 8 секунд честно говорим об этом.
  static Future<void> write(Future<void> Function() action) => guard(
        () => action().timeout(
          const Duration(seconds: 8),
          onTimeout: () => throw AppFailure.savedOffline,
        ),
      );
}
