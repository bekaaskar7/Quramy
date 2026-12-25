import 'package:dio/dio.dart';

import '../models/product.dart';
import '../services/food_api.dart';
import '../services/user_store.dart';
import '../utils/app_failure.dart';

class ProductRepository {
  const ProductRepository(this._api, this._store);

  final FoodApi _api;
  final UserStore _store;

  /// Сначала состав, введённый самим пользователем, потом Open Food Facts.
  /// null — продукта нет нигде.
  Future<Product?> find(String barcode) => guard(() async {
        final own = await _store.collection('products').doc(barcode).get();
        final data = own.data();
        if (data != null) return Product.fromMap(barcode, data);

        try {
          final response = await _api.getProduct(barcode);
          return response.product?.toProduct(barcode);
        } on DioException catch (e) {
          // «Нет такого товара» сервер присылает как 404. Это не ошибка.
          if (e.response?.statusCode == 404) return null;
          rethrow;
        }
      });

  Future<void> saveOwn(Product product) => UserStore.write(
        () => _store
            .collection('products')
            .doc(product.barcode)
            .set(product.toMap()),
      );
}
