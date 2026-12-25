import '../models/check_record.dart';
import '../repositories/history_repository.dart';
import 'list_cubit.dart';

class HistoryCubit extends ListCubit<CheckRecord> {
  HistoryCubit(this._repository);

  final HistoryRepository _repository;

  @override
  Stream<List<CheckRecord>> watch() => _repository.watch();

  Future<bool> delete(CheckRecord record) =>
      run(() => _repository.delete(record.id));
}
