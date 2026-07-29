enum StockAdjustmentType { add, deduct, manual }

extension StockAdjustmentTypeJson on StockAdjustmentType {
  String get value => name;

  static StockAdjustmentType fromString(String value) {
    return StockAdjustmentType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => StockAdjustmentType.manual,
    );
  }
}

/// Mirrors `StockAdjustment` in src/types/restaurant.ts / `stock_adjustments`.
class StockAdjustment {
  final String id;
  final String ingredientId;
  final double quantity;
  final StockAdjustmentType type;
  final String reason;
  final DateTime date;

  const StockAdjustment({
    required this.id,
    required this.ingredientId,
    required this.quantity,
    required this.type,
    required this.reason,
    required this.date,
  });

  factory StockAdjustment.fromJson(Map<String, dynamic> json) => StockAdjustment(
        id: json['id'] as String,
        ingredientId: json['ingredient_id'] as String,
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
        type: StockAdjustmentTypeJson.fromString(json['type'] as String),
        reason: json['reason'] as String? ?? '',
        date: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toInsertJson() => {
        'ingredient_id': ingredientId,
        'quantity': quantity,
        'type': type.value,
        'reason': reason,
      };
}
