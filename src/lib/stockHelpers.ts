import { MenuItem, Recipe, Ingredient, RecipeComponent } from '@/types/restaurant';
import { convertUnit } from './costEngine';

export interface ResolvedDeduction {
  ingredientId: string;
  ingredientName: string;
  quantity: number;
  unit: string;
}

/**
 * Recursively resolves a menu item's components (including sub-recipes)
 * down to base ingredient quantities for stock deduction.
 */
export function resolveMenuItemToIngredients(
  item: MenuItem,
  ingredients: Ingredient[],
  recipes: Recipe[],
  multiplier: number = 1
): ResolvedDeduction[] {
  const deductions = new Map<string, ResolvedDeduction>();

  function resolveComponents(components: RecipeComponent[], scale: number) {
    for (const comp of components) {
      if (comp.type === 'ingredient') {
        const ing = ingredients.find(i => i.id === comp.id);
        if (!ing) continue;
        const baseQty = comp.usageUnit
          ? convertUnit(comp.quantity, comp.usageUnit, ing.unit)
          : comp.quantity;
        const qty = baseQty * scale;
        const existing = deductions.get(comp.id);
        if (existing) {
          existing.quantity += qty;
        } else {
          deductions.set(comp.id, {
            ingredientId: comp.id,
            ingredientName: ing.name,
            quantity: qty,
            unit: ing.unit,
          });
        }
      } else {
        const recipe = recipes.find(r => r.id === comp.id);
        if (!recipe) continue;
        const baseQty = comp.usageUnit
          ? convertUnit(comp.quantity, comp.usageUnit, recipe.yieldUnit)
          : comp.quantity;
        const recipeScale = (baseQty * scale) / recipe.yieldQuantity;
        resolveComponents(recipe.components, recipeScale);
      }
    }
  }

  resolveComponents(item.components, multiplier);
  return Array.from(deductions.values());
}

export type AlertLevel = 'critical' | 'warning' | 'healthy';

export function getAlertLevel(stock: number, threshold: number): AlertLevel {
  if (threshold <= 0) return 'healthy';
  const ratio = stock / threshold;
  if (ratio <= 0.33) return 'critical';
  if (ratio <= 1) return 'warning';
  return 'healthy';
}

export function getAlertColor(level: AlertLevel): string {
  switch (level) {
    case 'critical': return 'hsl(var(--loss))';
    case 'warning': return 'hsl(var(--warning))';
    case 'healthy': return 'hsl(var(--profit))';
  }
}

export function getStockPercentage(stock: number, threshold: number): number {
  if (threshold <= 0) return 100;
  return Math.min(100, (stock / (threshold * 3)) * 100);
}
