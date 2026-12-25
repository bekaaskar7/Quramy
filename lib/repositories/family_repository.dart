import '../models/family_member.dart';
import '../services/user_store.dart';

class FamilyRepository {
  const FamilyRepository(this._store);

  final UserStore _store;

  Stream<List<FamilyMember>> watch() => UserStore.watch(
        _store.collection('family').orderBy('name'),
        FamilyMember.fromMap,
      );

  Future<List<FamilyMember>> getAll() =>
      UserStore.getAll(_store.collection('family'), FamilyMember.fromMap);

  /// Пустой id — создать, иначе изменить.
  Future<void> save(FamilyMember member) => UserStore.write(() {
        final family = _store.collection('family');
        final doc = member.id.isEmpty ? family.doc() : family.doc(member.id);
        return doc.set(member.toMap());
      });

  Future<void> delete(String id) =>
      UserStore.write(() => _store.collection('family').doc(id).delete());
}
