export type Unit = 'kg' | 'g' | 'litre' | 'ml' | 'piece';

export interface Ingredient {
  id: string;
  name: string;
  unit: Unit;
  purchaseQuantity: number;
  purchasePrice: number;
  usableQuantity: number;
  stock: number;
  lowStockThreshold: number;
}

export interface RecipeComponent {
  type: 'ingredient' | 'recipe';
  id: string;
  quantity: number;
  usageUnit?: Unit;
}

export interface Recipe {
  id: string;
  name: string;
  components: RecipeComponent[];
  yieldQuantity: number;
  yieldUnit: Unit;
}

export interface MenuItem {
  id: string;
  name: string;
  components: RecipeComponent[];
  sellingPrice: number;
  category: string;
}

export interface StockAdjustment {
  id: string;
  ingredientId: string;
  quantity: number;
  type: 'add' | 'deduct' | 'manual';
  reason: string;
  date: string;
}

export interface TrainingDocument {
  id: string;
  title: string;
  type: 'document' | 'video' | 'sop';
  url: string;
  assignedTo: string[];
  completedBy: string[];
  createdAt: string;
}

// Computed types
export interface IngredientCostBreakdown {
  baseCostPerUnit: number;
  costPerUsableUnit: number;
  wastagePercentage: number;
  wastageLoss: number;
}

export interface CostBreakdown {
  totalCost: number;
  componentCosts: { name: string; cost: number; quantity: number; unit: string }[];
  wastageLoss: number;
}
