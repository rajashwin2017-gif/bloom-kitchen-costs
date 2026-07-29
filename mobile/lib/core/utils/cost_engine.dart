import '../../data/models/cost_breakdown.dart';
import '../../data/models/ingredient.dart';
import '../../data/models/menu_item.dart';
import '../../data/models/recipe.dart';
import '../../data/models/recipe_component.dart';
import '../../data/models/unit.dart';

/// Line-for-line port of src/lib/costEngine.ts. Kept as free functions (no
/// class, no BLoC/UI dependency) exactly like the TS source, so it can be
/// unit-tested in isolation and reused from any bloc/cubit.

IngredientCostBreakdown getIngredientCost(Ingredient ingredient) {
  final baseCostPerUnit = ingredient.purchasePrice / ingredient.purchaseQuantity;
  final costPerUsableUnit = ingredient.purchasePrice / ingredient.usableQuantity;
  final wastagePercentage =
      ((ingredient.purchaseQuantity - ingredient.usableQuantity) / ingredient.purchaseQuantity) * 100;
  final wastageLoss = ingredient.purchasePrice - (baseCostPerUnit * ingredient.usableQuantity);

  return IngredientCostBreakdown(
    baseCostPerUnit: baseCostPerUnit,
    costPerUsableUnit: costPerUsableUnit,
    wastagePercentage: wastagePercentage,
    wastageLoss: wastageLoss,
  );
}

CostBreakdown getRecipeCost(
  Recipe recipe,
  List<Ingredient> ingredients,
  List<Recipe> recipes, {
  Set<String>? visited,
}) {
  final seen = visited ?? <String>{};
  if (seen.contains(recipe.id)) {
    return CostBreakdown.empty;
  }
  seen.add(recipe.id);

  double totalCost = 0;
  double wastageLoss = 0;
  final componentCosts = <ComponentCost>[];

  for (final comp in recipe.components) {
    if (comp.type == ComponentType.ingredient) {
      final ing = _findIngredient(ingredients, comp.id);
      if (ing != null) {
        final costs = getIngredientCost(ing);
        final baseQty =
            comp.usageUnit != null ? convertUnit(comp.quantity, comp.usageUnit!, ing.unit) : comp.quantity;
        final cost = costs.costPerUsableUnit * baseQty;
        final waste = costs.wastageLoss * (baseQty / ing.usableQuantity);
        totalCost += cost;
        wastageLoss += waste;
        componentCosts.add(ComponentCost(
          name: ing.name,
          cost: cost,
          quantity: comp.quantity,
          unit: (comp.usageUnit ?? ing.unit).value,
        ));
      }
    } else {
      final subRecipe = _findRecipe(recipes, comp.id);
      if (subRecipe != null) {
        final subCost = getRecipeCost(subRecipe, ingredients, recipes, visited: {...seen});
        final costPerUnit = subCost.totalCost / subRecipe.yieldQuantity;
        final baseQty = comp.usageUnit != null
            ? convertUnit(comp.quantity, comp.usageUnit!, subRecipe.yieldUnit)
            : comp.quantity;
        final cost = costPerUnit * baseQty;
        totalCost += cost;
        wastageLoss += subCost.wastageLoss * (baseQty / subRecipe.yieldQuantity);
        componentCosts.add(ComponentCost(
          name: subRecipe.name,
          cost: cost,
          quantity: comp.quantity,
          unit: (comp.usageUnit ?? subRecipe.yieldUnit).value,
        ));
      }
    }
  }

  return CostBreakdown(totalCost: totalCost, componentCosts: componentCosts, wastageLoss: wastageLoss);
}

CostBreakdown getMenuItemCost(MenuItem item, List<Ingredient> ingredients, List<Recipe> recipes) {
  double totalCost = 0;
  double wastageLoss = 0;
  final componentCosts = <ComponentCost>[];

  for (final comp in item.components) {
    if (comp.type == ComponentType.ingredient) {
      final ing = _findIngredient(ingredients, comp.id);
      if (ing != null) {
        final costs = getIngredientCost(ing);
        final baseQty =
            comp.usageUnit != null ? convertUnit(comp.quantity, comp.usageUnit!, ing.unit) : comp.quantity;
        final cost = costs.costPerUsableUnit * baseQty;
        final waste = costs.wastageLoss * (baseQty / ing.usableQuantity);
        totalCost += cost;
        wastageLoss += waste;
        componentCosts.add(ComponentCost(
          name: ing.name,
          cost: cost,
          quantity: comp.quantity,
          unit: (comp.usageUnit ?? ing.unit).value,
        ));
      }
    } else {
      final recipe = _findRecipe(recipes, comp.id);
      if (recipe != null) {
        final recipeCost = getRecipeCost(recipe, ingredients, recipes);
        final costPerUnit = recipeCost.totalCost / recipe.yieldQuantity;
        final baseQty =
            comp.usageUnit != null ? convertUnit(comp.quantity, comp.usageUnit!, recipe.yieldUnit) : comp.quantity;
        final cost = costPerUnit * baseQty;
        totalCost += cost;
        wastageLoss += recipeCost.wastageLoss * (baseQty / recipe.yieldQuantity);
        componentCosts.add(ComponentCost(
          name: recipe.name,
          cost: cost,
          quantity: comp.quantity,
          unit: (comp.usageUnit ?? recipe.yieldUnit).value,
        ));
      }
    }
  }

  return CostBreakdown(totalCost: totalCost, componentCosts: componentCosts, wastageLoss: wastageLoss);
}

String formatCurrency(double value) => '£${value.toStringAsFixed(2)}';

String formatPercentage(double value) => '${value.toStringAsFixed(1)}%';

/// Mirrors CONVERSION_MAP in costEngine.ts.
const Map<Unit, Map<Unit, double>> _conversionMap = {
  Unit.kg: {Unit.kg: 1, Unit.g: 1000},
  Unit.g: {Unit.g: 1, Unit.kg: 0.001},
  Unit.litre: {Unit.litre: 1, Unit.ml: 1000},
  Unit.ml: {Unit.ml: 1, Unit.litre: 0.001},
  Unit.piece: {Unit.piece: 1},
};

double convertUnit(double value, Unit fromUnit, Unit toUnit) {
  if (fromUnit == toUnit) return value;
  final fromBase = _conversionMap[fromUnit];
  if (fromBase == null) return value;
  final factor = fromBase[toUnit];
  if (factor == null) return value;
  return value * factor;
}

List<Unit> getCompatibleUnits(Unit unit) {
  return _conversionMap[unit]?.keys.toList() ?? [unit];
}

Ingredient? _findIngredient(List<Ingredient> ingredients, String id) {
  for (final i in ingredients) {
    if (i.id == id) return i;
  }
  return null;
}

Recipe? _findRecipe(List<Recipe> recipes, String id) {
  for (final r in recipes) {
    if (r.id == id) return r;
  }
  return null;
}
