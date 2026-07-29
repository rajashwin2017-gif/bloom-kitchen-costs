import 'recipe_component.dart';
import 'unit.dart';

/// Mirrors `Recipe` in src/types/restaurant.ts / the `recipes` table.
class Recipe {
  final String id;
  final String name;
  final List<RecipeComponent> components;
  final double yieldQuantity;
  final Unit yieldUnit;

  const Recipe({
    required this.id,
    required this.name,
    required this.components,
    required this.yieldQuantity,
    required this.yieldUnit,
  });

  Recipe copyWith({
    String? id,
    String? name,
    List<RecipeComponent>? components,
    double? yieldQuantity,
    Unit? yieldUnit,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      components: components ?? this.components,
      yieldQuantity: yieldQuantity ?? this.yieldQuantity,
      yieldUnit: yieldUnit ?? this.yieldUnit,
    );
  }

  factory Recipe.fromJson(Map<String, dynamic> json) => Recipe(
        id: json['id'] as String,
        name: json['name'] as String,
        components: ((json['components'] as List?) ?? [])
            .map((c) => RecipeComponent.fromJson(c as Map<String, dynamic>))
            .toList(),
        yieldQuantity: (json['yield_quantity'] as num?)?.toDouble() ?? 1,
        yieldUnit: UnitJson.fromString(json['yield_unit'] as String? ?? 'kg'),
      );

  Map<String, dynamic> toInsertJson() => {
        'name': name,
        'components': components.map((c) => c.toJson()).toList(),
        'yield_quantity': yieldQuantity,
        'yield_unit': yieldUnit.value,
      };
}
