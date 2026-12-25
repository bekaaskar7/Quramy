// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductResponseDto _$ProductResponseDtoFromJson(Map<String, dynamic> json) =>
    ProductResponseDto(
      product: json['product'] == null
          ? null
          : ProductDto.fromJson(json['product'] as Map<String, dynamic>),
    );

ProductDto _$ProductDtoFromJson(Map<String, dynamic> json) => ProductDto(
  productName: json['product_name'] as String?,
  productNameRu: json['product_name_ru'] as String?,
  brands: json['brands'] as String?,
  imageFrontSmallUrl: json['image_front_small_url'] as String?,
  ingredientsText: json['ingredients_text'] as String?,
  ingredientsTextRu: json['ingredients_text_ru'] as String?,
  allergensTags:
      (json['allergens_tags'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  tracesTags:
      (json['traces_tags'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  nutriments: json['nutriments'] as Map<String, dynamic>? ?? const {},
);
