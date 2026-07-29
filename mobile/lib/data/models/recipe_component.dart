import 'unit.dart';

enum ComponentType { ingredient, recipe }

extension ComponentTypeJson on ComponentType {
  String get value => name;

  static ComponentType fromString(String value) =>
      value == 'recipe' ? ComponentType.recipe : ComponentType.ingredient;
}

/// Mirrors `RecipeComponent` in src/types/restaurant.ts. Recipes and menu
/// items both store a `components` JSONB array of these on Supabase.
class RecipeComponent {
  final ComponentType type;
  final String id;
  final double quantity;
  final Unit? usageUnit;

  const RecipeComponent({
    required this.type,
    required this.id,
    required this.quantity,
    this.usageUnit,
  });

  RecipeComponent copyWith({
    ComponentType? type,
    String? id,
    double? quantity,
    Unit? usageUnit,
  }) {
    return RecipeComponent(
      type: type ?? this.type,
      id: id ?? this.id,
      quantity: quantity ?? this.quantity,
      usageUnit: usageUnit ?? this.usageUnit,
    );
  }

  factory RecipeComponent.fromJson(Map<String, dynamic> json) => RecipeComponent(
        type: ComponentTypeJson.fromString(json['type'] as String? ?? 'ingredient'),
        id: json['id'] as String,
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
        usageUnit: json['usageUnit'] != null ? UnitJson.fromString(json['usageUnit'] as String) : null,
      );

  Map<String, dynamic> toJson() => {
        'type': type.value,
        'id': id,
        'quantity': quantity,
        if (usageUnit != null) 'usageUnit': usageUnit!.value,
      };
}
