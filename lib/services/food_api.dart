import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/product_dto.dart';

part 'food_api.g.dart';

/// Open Food Facts: открытая база продуктов, ключ не нужен.
@RestApi(baseUrl: 'https://world.openfoodfacts.org/api/v2')
abstract class FoodApi {
  factory FoodApi(Dio dio, {String? baseUrl}) = _FoodApi;

  static const fields = 'product_name,product_name_ru,brands,'
      'image_front_small_url,ingredients_text,ingredients_text_ru,'
      'allergens_tags,traces_tags,nutriments';

  @GET('/product/{barcode}')
  Future<ProductResponseDto> getProduct(
    @Path('barcode') String barcode, {
    @Query('fields') String fields = FoodApi.fields,
  });
}

Dio createDio() => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
