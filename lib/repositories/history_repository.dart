import '../models/check_record.dart';
import '../services/user_store.dart';

class HistoryRepository {
  const HistoryRepository(this._store);

  final UserStore _store;

  Stream<List<CheckRecord>> watch() => UserStore.watch(
        _store
            .collection('checks')
            .orderBy('checkedAt', descending: true)
            .limit(100),
        CheckRecord.fromMap,
      );

  Future<void> add(CheckRecord record) => UserStore.write(
        () => _store.collection('checks').doc().set(record.toMap()),
      );

  Future<void> delete(String id) =>
      UserStore.write(() => _store.collection('checks').doc(id).delete());
}
