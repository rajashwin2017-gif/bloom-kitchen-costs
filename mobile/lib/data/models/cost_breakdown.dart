/// Mirrors `IngredientCostBreakdown` in src/types/restaurant.ts.
class IngredientCostBreakdown {
  final double baseCostPerUnit;
  final double costPerUsableUnit;
  final double wastagePercentage;
  final double wastageLoss;

  const IngredientCostBreakdown({
    required this.baseCostPerUnit,
    required this.costPerUsableUnit,
    required this.wastagePercentage,
    required this.wastageLoss,
  });
}

class ComponentCost {
  final String name;
  final double cost;
  final double quantity;
  final String unit;

  const ComponentCost({
    required this.name,
    required this.cost,
    required this.quantity,
    required this.unit,
  });
}

/// Mirrors `CostBreakdown` in src/types/restaurant.ts.
class CostBreakdown {
  final double totalCost;
  final List<ComponentCost> componentCosts;
  final double wastageLoss;

  const CostBreakdown({
    required this.totalCost,
    required this.componentCosts,
    required this.wastageLoss,
  });

  static const empty = CostBreakdown(totalCost: 0, componentCosts: [], wastageLoss: 0);
}

/// Mirrors `ResolvedDeduction` in src/lib/stockHelpers.ts.
class ResolvedDeduction {
  final String ingredientId;
  final String ingredientName;
  final double quantity;
  final String unit;

  const ResolvedDeduction({
    required this.ingredientId,
    required this.ingredientName,
    required this.quantity,
    required this.unit,
  });
}
