import '../models/family_member.dart';
import '../repositories/family_repository.dart';
import 'list_cubit.dart';

class FamilyCubit extends ListCubit<FamilyMember> {
  FamilyCubit(this._repository);

  final FamilyRepository _repository;

  @override
  Stream<List<FamilyMember>> watch() => _repository.watch();

  Future<bool> save(FamilyMember member) => run(() => _repository.save(member));

  Future<bool> delete(FamilyMember member) =>
      run(() => _repository.delete(member.id));
}
