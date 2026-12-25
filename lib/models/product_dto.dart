import 'package:json_annotation/json_annotation.dart';

import '../utils/allergen_checker.dart';
import 'allergen.dart';
import 'nutrient.dart';
import 'product.dart';

part 'product_dto.g.dart';

/// Ответ Open Food Facts как он есть.
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class ProductResponseDto {
  const ProductResponseDto({this.product});

  final ProductDto? product;

  factory ProductResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ProductResponseDtoFromJson(json);
}

@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class ProductDto {
  const ProductDto({
    this.productName,
    this.productNameRu,
    this.brands,
    this.imageFrontSmallUrl,
    this.ingredientsText,
    this.ingredientsTextRu,
    this.allergensTags = const [],
    this.tracesTags = const [],
    this.nutriments = const {},
  });

  final String? productName;
  final String? productNameRu;
  final String? brands;
  final String? imageFrontSmallUrl;
  final String? ingredientsText;
  final String? ingredientsTextRu;
  final List<String> allergensTags;
  final List<String> tracesTags;
  final Map<String, dynamic> nutriments;

  factory ProductDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDtoFromJson(json);

  Product toProduct(String barcode) {
    // Состав бывает на двух языках: проверяем оба текста, показываем один.
    final texts = [
      for (final t in [ingredientsTextRu, ingredientsText])
        if (t != null && t.trim().isNotEmpty) t.trim(),
    ];
    final found = [for (final t in texts) findInText(t)];
    final contains = {
      ...Allergen.fromTags(allergensTags),
      for (final f in found) ...f.contains,
    };
    final traces = {
      ...Allergen.fromTags(tracesTags),
      for (final f in found) ...f.traces,
    };
    return Product(
      barcode: barcode,
      name: _first([productNameRu, productName]),
      brand: brands ?? '',
      imageUrl: imageFrontSmallUrl,
      ingredients: texts.firstOrNull ?? '',
      contains: contains,
      traces: traces.difference(contains),
      nutrients: Nutrient.read(nutriments, (n) => n.key),
      compositionKnown: texts.isNotEmpty,
    );
  }

  static String _first(List<String?> values) => values.firstWhere(
        (v) => v != null && v.trim().isNotEmpty,
        orElse: () => '',
      )!;
}
