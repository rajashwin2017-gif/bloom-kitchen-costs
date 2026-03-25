import { Ingredient, Recipe, MenuItem, TrainingDocument } from '@/types/restaurant';

export const sampleIngredients: Ingredient[] = [
  { id: 'ing-1', name: 'Onion', unit: 'kg', purchaseQuantity: 1, purchasePrice: 1.50, usableQuantity: 0.8, stock: 25, lowStockThreshold: 5 },
  { id: 'ing-2', name: 'Burger Bun', unit: 'piece', purchaseQuantity: 12, purchasePrice: 3.60, usableQuantity: 12, stock: 48, lowStockThreshold: 12 },
  { id: 'ing-3', name: 'Mayonnaise', unit: 'kg', purchaseQuantity: 1, purchasePrice: 4.00, usableQuantity: 0.95, stock: 8, lowStockThreshold: 2 },
  { id: 'ing-4', name: 'Ketchup', unit: 'kg', purchaseQuantity: 1, purchasePrice: 3.00, usableQuantity: 0.98, stock: 10, lowStockThreshold: 2 },
  { id: 'ing-5', name: 'Mustard', unit: 'kg', purchaseQuantity: 0.5, purchasePrice: 2.50, usableQuantity: 0.48, stock: 4, lowStockThreshold: 1 },
  { id: 'ing-6', name: 'Beef Patty', unit: 'piece', purchaseQuantity: 20, purchasePrice: 18.00, usableQuantity: 20, stock: 40, lowStockThreshold: 10 },
  { id: 'ing-7', name: 'Lettuce', unit: 'kg', purchaseQuantity: 1, purchasePrice: 2.00, usableQuantity: 0.7, stock: 5, lowStockThreshold: 2 },
  { id: 'ing-8', name: 'Tomato', unit: 'kg', purchaseQuantity: 1, purchasePrice: 2.50, usableQuantity: 0.85, stock: 8, lowStockThreshold: 3 },
  { id: 'ing-9', name: 'Cheese Slice', unit: 'piece', purchaseQuantity: 24, purchasePrice: 6.00, usableQuantity: 24, stock: 72, lowStockThreshold: 24 },
  { id: 'ing-10', name: 'French Fries (Frozen)', unit: 'kg', purchaseQuantity: 2.5, purchasePrice: 5.00, usableQuantity: 2.5, stock: 15, lowStockThreshold: 5 },
];

export const sampleRecipes: Recipe[] = [
  {
    id: 'rec-1',
    name: 'Chef Special Sauce',
    components: [
      { type: 'ingredient', id: 'ing-3', quantity: 0.1 },
      { type: 'ingredient', id: 'ing-4', quantity: 0.05 },
      { type: 'ingredient', id: 'ing-5', quantity: 0.02 },
    ],
    yieldQuantity: 0.17,
    yieldUnit: 'kg',
  },
  {
    id: 'rec-2',
    name: 'Fresh Salad Mix',
    components: [
      { type: 'ingredient', id: 'ing-7', quantity: 0.05 },
      { type: 'ingredient', id: 'ing-8', quantity: 0.03 },
      { type: 'ingredient', id: 'ing-1', quantity: 0.02 },
    ],
    yieldQuantity: 0.1,
    yieldUnit: 'kg',
  },
];

export const sampleMenuItems: MenuItem[] = [
  {
    id: 'menu-1',
    name: 'Classic Burger',
    components: [
      { type: 'ingredient', id: 'ing-2', quantity: 1 },
      { type: 'ingredient', id: 'ing-6', quantity: 1 },
      { type: 'ingredient', id: 'ing-1', quantity: 0.03 },
      { type: 'recipe', id: 'rec-1', quantity: 0.03 },
      { type: 'recipe', id: 'rec-2', quantity: 0.08 },
    ],
    sellingPrice: 8.99,
    category: 'Burgers',
  },
  {
    id: 'menu-2',
    name: 'Cheese Burger',
    components: [
      { type: 'ingredient', id: 'ing-2', quantity: 1 },
      { type: 'ingredient', id: 'ing-6', quantity: 1 },
      { type: 'ingredient', id: 'ing-9', quantity: 2 },
      { type: 'ingredient', id: 'ing-1', quantity: 0.03 },
      { type: 'recipe', id: 'rec-1', quantity: 0.03 },
      { type: 'recipe', id: 'rec-2', quantity: 0.08 },
    ],
    sellingPrice: 10.99,
    category: 'Burgers',
  },
  {
    id: 'menu-3',
    name: 'Fries (Regular)',
    components: [
      { type: 'ingredient', id: 'ing-10', quantity: 0.15 },
    ],
    sellingPrice: 3.49,
    category: 'Sides',
  },
];

export const sampleTrainingDocs: TrainingDocument[] = [
  { id: 'train-1', title: 'Kitchen Safety Guidelines', type: 'document', url: '', assignedTo: ['All Staff'], completedBy: [], createdAt: '2024-01-15' },
  { id: 'train-2', title: 'Burger Assembly SOP', type: 'sop', url: '', assignedTo: ['Kitchen Team'], completedBy: ['John'], createdAt: '2024-02-01' },
  { id: 'train-3', title: 'Food Hygiene Training', type: 'video', url: '', assignedTo: ['All Staff'], completedBy: ['John', 'Sarah'], createdAt: '2024-02-10' },
];
