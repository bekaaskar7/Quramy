import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../utils/app_failure.dart';

enum ListStatus { loading, ready, failed }

class ListState<T> extends Equatable {
  const ListState({
    this.status = ListStatus.loading,
    this.items = const [],
    this.failure,
  });

  final ListStatus status;
  final List<T> items;

  /// При status == ready это ошибка действия: список цел, показываем подсказку.
  final AppFailure? failure;

  @override
  List<Object?> get props => [status, items, failure];
}

/// Список, который сам обновляется из Firestore.
abstract class ListCubit<T> extends Cubit<ListState<T>> {
  ListCubit() : super(ListState<T>()) {
    load();
  }

  StreamSubscription<List<T>>? _sub;

  Stream<List<T>> watch();

  /// Первая загрузка и кнопка «Повторить».
  void load() {
    _sub?.cancel();
    emit(ListState<T>());
    try {
      _sub = watch().listen(
        (items) => emit(ListState(status: ListStatus.ready, items: items)),
        onError: _fail,
      );
    } catch (e) {
      _fail(e);
    }
  }

  void _fail(Object e) => emit(
        ListState(status: ListStatus.failed, failure: AppFailure.from(e)),
      );

  /// Выполняет изменение. true — сохранено (сразу или в очереди без сети).
  Future<bool> run(Future<void> Function() action) async {
    AppFailure? failure;
    try {
      await action();
    } catch (e) {
      failure = AppFailure.from(e);
    }
    if (failure != null && !isClosed) {
      // Сначала сброс, иначе одинаковая ошибка второй раз не покажется.
      emit(ListState(status: state.status, items: state.items));
      emit(
        ListState(status: state.status, items: state.items, failure: failure),
      );
    }
    return failure == null || failure == AppFailure.savedOffline;
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
