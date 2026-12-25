import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/check_record.dart';
import '../models/product.dart';
import '../models/verdict.dart';
import '../repositories/family_repository.dart';
import '../repositories/history_repository.dart';
import '../repositories/product_repository.dart';
import '../utils/allergen_checker.dart';
import '../utils/app_failure.dart';

sealed class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductLoading extends ProductState {
  const ProductLoading();
}

class ProductNotFound extends ProductState {
  const ProductNotFound();
}

class ProductFailed extends ProductState {
  const ProductFailed(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}

class ProductChecked extends ProductState {
  const ProductChecked(this.product, this.verdicts, {this.failure});

  final Product product;
  final List<Verdict> verdicts;

  /// Результат есть, но сохранить его не получилось.
  final AppFailure? failure;

  /// Худший результат по семье. null — в семье пока никого нет.
  VerdictLevel? get worst => verdicts.firstOrNull?.level;

  @override
  List<Object?> get props => [product, verdicts, failure];
}

/// Главная бизнес-функция: штрихкод → состав → вердикт для каждого.
class ProductCubit extends Cubit<ProductState> {
  ProductCubit(this.barcode, this._products, this._family, this._history)
      : super(const ProductLoading());

  final String barcode;
  final ProductRepository _products;
  final FamilyRepository _family;
  final HistoryRepository _history;

  Future<void> check() async {
    emit(const ProductLoading());
    try {
      final product = await _products.find(barcode);
      if (isClosed) return;
      if (product == null) return emit(const ProductNotFound());
      await _show(product);
    } catch (e) {
      if (!isClosed) emit(ProductFailed(AppFailure.from(e)));
    }
  }

  /// Пользователь сам отметил аллергены с упаковки.
  Future<void> saveOwn(Product product) async {
    emit(const ProductLoading());
    AppFailure? failure;
    try {
      await _products.saveOwn(product);
    } catch (e) {
      failure = AppFailure.from(e);
    }
    try {
      await _show(product, failure: failure);
    } catch (e) {
      if (!isClosed) emit(ProductFailed(AppFailure.from(e)));
    }
  }

  Future<void> _show(Product product, {AppFailure? failure}) async {
    final verdicts = checkProduct(product, await _family.getAll());
    if (isClosed) return;
    final result = ProductChecked(product, verdicts, failure: failure);
    emit(result);

    final level = result.worst;
    if (level == null) return;
    try {
      await _history.add(
        CheckRecord(
          barcode: barcode,
          productName: product.name,
          level: level,
          checkedAt: DateTime.now(),
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(ProductChecked(product, verdicts, failure: AppFailure.from(e)));
    }
  }
}
