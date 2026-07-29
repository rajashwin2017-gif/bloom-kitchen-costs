import 'package:flutter/material.dart';

import '../../data/models/cost_breakdown.dart';
import '../../data/models/ingredient.dart';
import '../../data/models/menu_item.dart';
import '../../data/models/recipe.dart';
import '../../data/models/recipe_component.dart';
import '../../data/models/unit.dart';
import '../theme/app_colors.dart';
import 'cost_engine.dart';

/// Port of src/lib/stockHelpers.ts.

/// Recursively resolves a menu item's components (including sub-recipes)
/// down to base ingredient quantities for stock deduction.
List<ResolvedDeduction> resolveMenuItemToIngredients(
  MenuItem item,
  List<Ingredient> ingredients,
  List<Recipe> recipes, [
  double multiplier = 1,
]) {
  final deductions = <String, ResolvedDeduction>{};

  void resolveComponents(List<RecipeComponent> components, double scale) {
    for (final comp in components) {
      if (comp.type == ComponentType.ingredient) {
        Ingredient? ing;
        for (final i in ingredients) {
          if (i.id == comp.id) {
            ing = i;
            break;
          }
        }
        if (ing == null) continue;
        final baseQty =
            comp.usageUnit != null ? convertUnit(comp.quantity, comp.usageUnit!, ing.unit) : comp.quantity;
        final qty = baseQty * scale;
        final existing = deductions[comp.id];
        if (existing != null) {
          deductions[comp.id] = ResolvedDeduction(
            ingredientId: existing.ingredientId,
            ingredientName: existing.ingredientName,
            quantity: existing.quantity + qty,
            unit: existing.unit,
          );
        } else {
          deductions[comp.id] = ResolvedDeduction(
            ingredientId: comp.id,
            ingredientName: ing.name,
            quantity: qty,
            unit: ing.unit.value,
          );
        }
      } else {
        Recipe? recipe;
        for (final r in recipes) {
          if (r.id == comp.id) {
            recipe = r;
            break;
          }
        }
        if (recipe == null) continue;
        final baseQty = comp.usageUnit != null
            ? convertUnit(comp.quantity, comp.usageUnit!, recipe.yieldUnit)
            : comp.quantity;
        final recipeScale = (baseQty * scale) / recipe.yieldQuantity;
        resolveComponents(recipe.components, recipeScale);
      }
    }
  }

  resolveComponents(item.components, multiplier);
  return deductions.values.toList();
}

enum AlertLevel { critical, warning, healthy }

AlertLevel getAlertLevel(double stock, double threshold) {
  if (threshold <= 0) return AlertLevel.healthy;
  final ratio = stock / threshold;
  if (ratio <= 0.33) return AlertLevel.critical;
  if (ratio <= 1) return AlertLevel.warning;
  return AlertLevel.healthy;
}

Color getAlertColor(AlertLevel level, ColorTokens tokens) {
  switch (level) {
    case AlertLevel.critical:
      return tokens.loss;
    case AlertLevel.warning:
      return tokens.warning;
    case AlertLevel.healthy:
      return tokens.profit;
  }
}

double getStockPercentage(double stock, double threshold) {
  if (threshold <= 0) return 100;
  final pct = (stock / (threshold * 3)) * 100;
  return pct > 100 ? 100 : pct;
}
