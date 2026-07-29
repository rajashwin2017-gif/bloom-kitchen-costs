import 'recipe_component.dart';

/// Mirrors `MenuItem` in src/types/restaurant.ts / the `menu_items` table.
class MenuItem {
  final String id;
  final String name;
  final List<RecipeComponent> components;
  final double sellingPrice;
  final String category;

  const MenuItem({
    required this.id,
    required this.name,
    required this.components,
    required this.sellingPrice,
    required this.category,
  });

  MenuItem copyWith({
    String? id,
    String? name,
    List<RecipeComponent>? components,
    double? sellingPrice,
    String? category,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      components: components ?? this.components,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      category: category ?? this.category,
    );
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as String,
        name: json['name'] as String,
        components: ((json['components'] as List?) ?? [])
            .map((c) => RecipeComponent.fromJson(c as Map<String, dynamic>))
            .toList(),
        sellingPrice: (json['selling_price'] as num?)?.toDouble() ?? 0,
        category: json['category'] as String? ?? '',
      );

  Map<String, dynamic> toInsertJson() => {
        'name': name,
        'components': components.map((c) => c.toJson()).toList(),
        'selling_price': sellingPrice,
        'category': category,
      };
}
