import { Ingredient, Recipe, MenuItem, IngredientCostBreakdown, CostBreakdown, RecipeComponent } from '@/types/restaurant';

export function getIngredientCost(ingredient: Ingredient): IngredientCostBreakdown {
  const baseCostPerUnit = ingredient.purchasePrice / ingredient.purchaseQuantity;
  const costPerUsableUnit = ingredient.purchasePrice / ingredient.usableQuantity;
  const wastagePercentage = ((ingredient.purchaseQuantity - ingredient.usableQuantity) / ingredient.purchaseQuantity) * 100;
  const wastageLoss = ingredient.purchasePrice - (baseCostPerUnit * ingredient.usableQuantity);

  return { baseCostPerUnit, costPerUsableUnit, wastagePercentage, wastageLoss };
}

export function getRecipeCost(
  recipe: Recipe,
  ingredients: Ingredient[],
  recipes: Recipe[],
  visited: Set<string> = new Set()
): CostBreakdown {
  if (visited.has(recipe.id)) {
    return { totalCost: 0, componentCosts: [], wastageLoss: 0 };
  }
  visited.add(recipe.id);

  let totalCost = 0;
  let wastageLoss = 0;
  const componentCosts: CostBreakdown['componentCosts'] = [];

  for (const comp of recipe.components) {
    if (comp.type === 'ingredient') {
      const ing = ingredients.find(i => i.id === comp.id);
      if (ing) {
        const costs = getIngredientCost(ing);
        // Convert usage quantity to ingredient's base unit
        const baseQty = comp.usageUnit ? convertUnit(comp.quantity, comp.usageUnit, ing.unit) : comp.quantity;
        const cost = costs.costPerUsableUnit * baseQty;
        const waste = costs.wastageLoss * (baseQty / ing.usableQuantity);
        totalCost += cost;
        wastageLoss += waste;
        componentCosts.push({ name: ing.name, cost, quantity: comp.quantity, unit: comp.usageUnit || ing.unit });
      }
    } else {
      const subRecipe = recipes.find(r => r.id === comp.id);
      if (subRecipe) {
        const subCost = getRecipeCost(subRecipe, ingredients, recipes, new Set(visited));
        const costPerUnit = subCost.totalCost / subRecipe.yieldQuantity;
        const baseQty = comp.usageUnit ? convertUnit(comp.quantity, comp.usageUnit, subRecipe.yieldUnit) : comp.quantity;
        const cost = costPerUnit * baseQty;
        totalCost += cost;
        wastageLoss += subCost.wastageLoss * (baseQty / subRecipe.yieldQuantity);
        componentCosts.push({ name: subRecipe.name, cost, quantity: comp.quantity, unit: comp.usageUnit || subRecipe.yieldUnit });
      }
    }
  }

  return { totalCost, componentCosts, wastageLoss };
}

export function getMenuItemCost(
  item: MenuItem,
  ingredients: Ingredient[],
  recipes: Recipe[]
): CostBreakdown {
  let totalCost = 0;
  let wastageLoss = 0;
  const componentCosts: CostBreakdown['componentCosts'] = [];

  for (const comp of item.components) {
    if (comp.type === 'ingredient') {
      const ing = ingredients.find(i => i.id === comp.id);
      if (ing) {
        const costs = getIngredientCost(ing);
        const baseQty = comp.usageUnit ? convertUnit(comp.quantity, comp.usageUnit, ing.unit) : comp.quantity;
        const cost = costs.costPerUsableUnit * baseQty;
        const waste = costs.wastageLoss * (baseQty / ing.usableQuantity);
        totalCost += cost;
        wastageLoss += waste;
        componentCosts.push({ name: ing.name, cost, quantity: comp.quantity, unit: comp.usageUnit || ing.unit });
      }
    } else {
      const recipe = recipes.find(r => r.id === comp.id);
      if (recipe) {
        const recipeCost = getRecipeCost(recipe, ingredients, recipes);
        const costPerUnit = recipeCost.totalCost / recipe.yieldQuantity;
        const baseQty = comp.usageUnit ? convertUnit(comp.quantity, comp.usageUnit, recipe.yieldUnit) : comp.quantity;
        const cost = costPerUnit * baseQty;
        totalCost += cost;
        wastageLoss += recipeCost.wastageLoss * (baseQty / recipe.yieldQuantity);
        componentCosts.push({ name: recipe.name, cost, quantity: comp.quantity, unit: comp.usageUnit || recipe.yieldUnit });
      }
    }
  }

  return { totalCost, componentCosts, wastageLoss };
}

export function formatCurrency(value: number): string {
  return `£${value.toFixed(2)}`;
}

// Unit conversion utilities
const CONVERSION_MAP: Record<string, Record<string, number>> = {
  kg: { kg: 1, g: 1000 },
  g: { g: 1, kg: 0.001 },
  litre: { litre: 1, ml: 1000 },
  ml: { ml: 1, litre: 0.001 },
  piece: { piece: 1 },
};

export function convertUnit(value: number, fromUnit: string, toUnit: string): number {
  if (fromUnit === toUnit) return value;
  const fromBase = CONVERSION_MAP[fromUnit];
  if (!fromBase) return value;
  const factor = fromBase[toUnit];
  if (factor === undefined) return value;
  return value * factor;
}

export function getCompatibleUnits(unit: string): string[] {
  return Object.keys(CONVERSION_MAP[unit] || { [unit]: 1 });
}

export function formatPercentage(value: number): string {
  return `${value.toFixed(1)}%`;
}

export function exportToCSV(data: Record<string, unknown>[], filename: string) {
  if (data.length === 0) return;
  const headers = Object.keys(data[0]);
  const csv = [
    headers.join(','),
    ...data.map(row => headers.map(h => JSON.stringify(row[h] ?? '')).join(','))
  ].join('\n');
  downloadFile(csv, `${filename}.csv`, 'text/csv');
}

export function exportToJSON(data: unknown, filename: string) {
  downloadFile(JSON.stringify(data, null, 2), `${filename}.json`, 'application/json');
}

function downloadFile(content: string, filename: string, type: string) {
  const blob = new Blob([content], { type });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  a.click();
  URL.revokeObjectURL(url);
}
