import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../../data/models/ingredient.dart';
import '../../data/models/recipe.dart';
import '../../data/models/recipe_component.dart';
import '../../data/models/unit.dart';

/// Search-to-add component picker shared by the Recipe and Menu Item forms
/// — both need the exact same "search ingredients/recipes, tap a chip to
/// add" interaction from RecipesPage.tsx / MenuItemsPage.tsx, so it's a
/// single reusable widget rather than two copies.
class ComponentPicker extends StatefulWidget {
  final List<Ingredient> ingredients;
  final List<Recipe> recipes;
  final void Function(ComponentType type, String id, Unit? baseUnit) onAdd;

  const ComponentPicker({
    super.key,
    required this.ingredients,
    required this.recipes,
    required this.onAdd,
  });

  @override
  State<ComponentPicker> createState() => _ComponentPickerState();
}

class _ComponentPickerState extends State<ComponentPicker> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final query = _search.text.toLowerCase();
    final filteredIngredients =
        query.isEmpty ? <Ingredient>[] : widget.ingredients.where((i) => i.name.toLowerCase().contains(query)).toList();
    final filteredRecipes =
        query.isEmpty ? <Recipe>[] : widget.recipes.where((r) => r.name.toLowerCase().contains(query)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ADD COMPONENT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
        const SizedBox(height: 6),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(hintText: 'Search ingredients or recipes…', prefixIcon: Icon(Icons.search, size: 18)),
        ),
        if (query.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in filteredIngredients)
                ActionChip(
                  label: Text(i.name),
                  onPressed: () {
                    widget.onAdd(ComponentType.ingredient, i.id, i.unit);
                    _search.clear();
                    setState(() {});
                  },
                ),
              for (final r in filteredRecipes)
                ActionChip(
                  avatar: const Icon(Icons.menu_book, size: 14),
                  label: Text(r.name),
                  labelStyle: TextStyle(color: t.sidebarPrimary),
                  side: BorderSide(color: t.sidebarPrimary.withValues(alpha: 0.3)),
                  onPressed: () {
                    widget.onAdd(ComponentType.recipe, r.id, r.yieldUnit);
                    _search.clear();
                    setState(() {});
                  },
                ),
              if (filteredIngredients.isEmpty && filteredRecipes.isEmpty)
                Text('No matches', style: TextStyle(fontSize: 12, color: t.mutedForeground)),
            ],
          ),
        ],
      ],
    );
  }
}
