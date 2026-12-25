import 'package:equatable/equatable.dart';

import 'allergen.dart';
import 'nutrient.dart';

class Product extends Equatable {
  const Product({
    required this.barcode,
    this.name = '',
    this.brand = '',
    this.imageUrl,
    this.ingredients = '',
    this.contains = const {},
    this.traces = const {},
    this.nutrients = const {},
    required this.compositionKnown,
    this.enteredByUser = false,
  });

  final String barcode;
  final String name;
  final String brand;
  final String? imageUrl;
  final String ingredients;
  final Set<Allergen> contains;
  final Set<Allergen> traces;

  /// На 100 г. Чего нет в базе, того нет и здесь.
  final Map<Nutrient, double> nutrients;

  /// false: в базе нет состава, значит отсутствие аллергенов ничего не доказывает.
  final bool compositionKnown;

  /// Состав ввёл сам пользователь с упаковки.
  final bool enteredByUser;

  factory Product.fromMap(String barcode, Map<String, dynamic> map) => Product(
        barcode: barcode,
        name: map['name'] as String? ?? '',
        brand: map['brand'] as String? ?? '',
        imageUrl: map['imageUrl'] as String?,
        ingredients: map['ingredients'] as String? ?? '',
        nutrients: Nutrient.fromMap(map['nutrients']),
        contains: Allergen.fromNames(map['contains'] as List? ?? const []),
        traces: Allergen.fromNames(map['traces'] as List? ?? const []),
        compositionKnown: true,
        enteredByUser: true,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'brand': brand,
        'imageUrl': imageUrl,
        'ingredients': ingredients,
        'nutrients': Nutrient.toMap(nutrients),
        'contains': [for (final a in contains) a.name],
        'traces': [for (final a in traces) a.name],
      };

  @override
  List<Object?> get props => [
        barcode, name, brand, imageUrl, ingredients, //
        contains, traces, nutrients, compositionKnown, enteredByUser,
      ];
}
