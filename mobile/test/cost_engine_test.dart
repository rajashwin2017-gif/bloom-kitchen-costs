import 'package:flutter_test/flutter_test.dart';
import 'package:costchef_mobile/core/utils/cost_engine.dart';
import 'package:costchef_mobile/core/utils/stock_helpers.dart';
import 'package:costchef_mobile/data/models/ingredient.dart';
import 'package:costchef_mobile/data/models/menu_item.dart';
import 'package:costchef_mobile/data/models/recipe.dart';
import 'package:costchef_mobile/data/models/recipe_component.dart';
import 'package:costchef_mobile/data/models/unit.dart';

Ingredient _flour({double purchaseQty = 1000, double price = 5, double usableQty = 900}) => Ingredient(
      id: 'flour',
      name: 'Flour',
      unit: Unit.g,
      purchaseQuantity: purchaseQty,
      purchasePrice: price,
      usableQuantity: usableQty,
      stock: 5000,
      lowStockThreshold: 500,
    );

void main() {
  group('getIngredientCost', () {
    test('computes base cost, usable cost and wastage parity with costEngine.ts', () {
      final result = getIngredientCost(_flour());
      expect(result.baseCostPerUnit, closeTo(0.005, 1e-9));
      expect(result.costPerUsableUnit, closeTo(5 / 900, 1e-9));
      expect(result.wastagePercentage, closeTo(10.0, 1e-9));
      expect(result.wastageLoss, closeTo(0.5, 1e-9));
    });
  });

  group('unit conversion', () {
    test('convertUnit matches CONVERSION_MAP', () {
      expect(convertUnit(1, Unit.kg, Unit.g), 1000);
      expect(convertUnit(500, Unit.g, Unit.kg), 0.5);
      expect(convertUnit(1, Unit.litre, Unit.ml), 1000);
      expect(convertUnit(1, Unit.piece, Unit.piece), 1);
      // No conversion factor defined -> value passes through unchanged.
      expect(convertUnit(5, Unit.kg, Unit.piece), 5);
    });

    test('getCompatibleUnits mirrors the map keys', () {
      expect(getCompatibleUnits(Unit.kg), containsAll([Unit.kg, Unit.g]));
      expect(getCompatibleUnits(Unit.piece), [Unit.piece]);
    });
  });

  group('getRecipeCost', () {
    test('sums ingredient components using usable cost per unit', () {
      final flour = _flour();
      final recipe = Recipe(
        id: 'dough',
        name: 'Dough',
        components: [
          const RecipeComponent(type: ComponentType.ingredient, id: 'flour', quantity: 500, usageUnit: Unit.g),
        ],
        yieldQuantity: 500,
        yieldUnit: Unit.g,
      );

      final cost = getRecipeCost(recipe, [flour], []);
      final expectedCost = (5 / 900) * 500;
      expect(cost.totalCost, closeTo(expectedCost, 1e-9));
      expect(cost.componentCosts.single.name, 'Flour');
    });

    test('resolves nested sub-recipes and scales by yield', () {
      final flour = _flour();
      final dough = Recipe(
        id: 'dough',
        name: 'Dough',
        components: [
          const RecipeComponent(type: ComponentType.ingredient, id: 'flour', quantity: 1000, usageUnit: Unit.g),
        ],
        yieldQuantity: 1000,
        yieldUnit: Unit.g,
      );
      final pizzaBase = Recipe(
        id: 'pizza_base',
        name: 'Pizza Base',
        components: [
          const RecipeComponent(type: ComponentType.recipe, id: 'dough', quantity: 200, usageUnit: Unit.g),
        ],
        yieldQuantity: 200,
        yieldUnit: Unit.g,
      );

      final doughCost = getRecipeCost(dough, [flour], [dough, pizzaBase]);
      final baseCost = getRecipeCost(pizzaBase, [flour], [dough, pizzaBase]);

      final expectedCostPerUnit = doughCost.totalCost / dough.yieldQuantity;
      expect(baseCost.totalCost, closeTo(expectedCostPerUnit * 200, 1e-9));
    });

    test('cycle protection returns empty cost instead of infinite recursion', () {
      final selfReferencing = Recipe(
        id: 'loop',
        name: 'Loop',
        components: [
          const RecipeComponent(type: ComponentType.recipe, id: 'loop', quantity: 1, usageUnit: Unit.g),
        ],
        yieldQuantity: 1,
        yieldUnit: Unit.g,
      );

      final cost = getRecipeCost(selfReferencing, [], [selfReferencing]);
      expect(cost.totalCost, 0);
    });
  });

  group('getMenuItemCost + margin math', () {
    test('menu item cost/profit/margin matches Dashboard.tsx derivation', () {
      final flour = _flour();
      final item = MenuItem(
        id: 'bread',
        name: 'Bread',
        components: [
          const RecipeComponent(type: ComponentType.ingredient, id: 'flour', quantity: 900, usageUnit: Unit.g),
        ],
        sellingPrice: 6.0,
        category: 'Bakery',
      );

      final cost = getMenuItemCost(item, [flour], []);
      final profit = item.sellingPrice - cost.totalCost;
      final margin = item.sellingPrice > 0 ? (profit / item.sellingPrice) * 100 : 0;

      expect(cost.totalCost, closeTo(5.0, 1e-9)); // 900 * (5/900)
      expect(profit, closeTo(1.0, 1e-9));
      expect(margin, closeTo(16.666666, 1e-3));
    });
  });

  group('resolveMenuItemToIngredients', () {
    test('aggregates repeated ingredient usage across components', () {
      final flour = _flour();
      final item = MenuItem(
        id: 'combo',
        name: 'Combo',
        components: [
          const RecipeComponent(type: ComponentType.ingredient, id: 'flour', quantity: 100, usageUnit: Unit.g),
          const RecipeComponent(type: ComponentType.ingredient, id: 'flour', quantity: 50, usageUnit: Unit.g),
        ],
        sellingPrice: 3,
        category: '',
      );

      final deductions = resolveMenuItemToIngredients(item, [flour], [], 2);
      expect(deductions.single.quantity, closeTo(300, 1e-9)); // (100+50) * multiplier 2
    });
  });

  group('formatting', () {
    test('formatCurrency uses GBP symbol and 2 decimals', () {
      expect(formatCurrency(3.5), '£3.50');
    });

    test('formatPercentage uses 1 decimal', () {
      expect(formatPercentage(16.6666), '16.7%');
    });
  });

  group('getAlertLevel', () {
    test('classifies stock ratio into critical/warning/healthy', () {
      expect(getAlertLevel(1, 10), AlertLevel.critical); // ratio 0.1
      expect(getAlertLevel(5, 10), AlertLevel.warning); // ratio 0.5
      expect(getAlertLevel(20, 10), AlertLevel.healthy); // ratio 2.0
      expect(getAlertLevel(5, 0), AlertLevel.healthy); // no threshold set
    });
  });
}
