import 'unit.dart';

/// Mirrors `Ingredient` in src/types/restaurant.ts / the `ingredients` table.
/// JSON keys here are the Postgres snake_case column names — conversion
/// happens in this model, same role as `mapIngredient()` in AppContext.tsx.
class Ingredient {
  final String id;
  final String name;
  final Unit unit;
  final double purchaseQuantity;
  final double purchasePrice;
  final double usableQuantity;
  final double stock;
  final double lowStockThreshold;

  const Ingredient({
    required this.id,
    required this.name,
    required this.unit,
    required this.purchaseQuantity,
    required this.purchasePrice,
    required this.usableQuantity,
    required this.stock,
    required this.lowStockThreshold,
  });

  Ingredient copyWith({
    String? id,
    String? name,
    Unit? unit,
    double? purchaseQuantity,
    double? purchasePrice,
    double? usableQuantity,
    double? stock,
    double? lowStockThreshold,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      purchaseQuantity: purchaseQuantity ?? this.purchaseQuantity,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      usableQuantity: usableQuantity ?? this.usableQuantity,
      stock: stock ?? this.stock,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    );
  }

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        id: json['id'] as String,
        name: json['name'] as String,
        unit: UnitJson.fromString(json['unit'] as String),
        purchaseQuantity: (json['purchase_quantity'] as num?)?.toDouble() ?? 0,
        purchasePrice: (json['purchase_price'] as num?)?.toDouble() ?? 0,
        usableQuantity: (json['usable_quantity'] as num?)?.toDouble() ?? 0,
        stock: (json['stock'] as num?)?.toDouble() ?? 0,
        lowStockThreshold: (json['low_stock_threshold'] as num?)?.toDouble() ?? 0,
      );

  /// For inserts/updates. `id` is omitted — Postgres generates it.
  Map<String, dynamic> toInsertJson() => {
        'name': name,
        'unit': unit.value,
        'purchase_quantity': purchaseQuantity,
        'purchase_price': purchasePrice,
        'usable_quantity': usableQuantity,
        'stock': stock,
        'low_stock_threshold': lowStockThreshold,
      };
}
