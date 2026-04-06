import React, { createContext, useContext, useState, ReactNode, useCallback } from 'react';
import { resolveMenuItemToIngredients } from '@/lib/stockHelpers';
import { Ingredient, Recipe, MenuItem, StockAdjustment, TrainingDocument } from '@/types/restaurant';
import { sampleIngredients, sampleRecipes, sampleMenuItems, sampleTrainingDocs } from '@/data/sampleData';

interface AppState {
  ingredients: Ingredient[];
  recipes: Recipe[];
  menuItems: MenuItem[];
  stockAdjustments: StockAdjustment[];
  trainingDocs: TrainingDocument[];
  addIngredient: (ing: Omit<Ingredient, 'id'>) => void;
  updateIngredient: (id: string, ing: Partial<Ingredient>) => void;
  deleteIngredient: (id: string) => void;
  addRecipe: (recipe: Omit<Recipe, 'id'>) => void;
  updateRecipe: (id: string, recipe: Partial<Recipe>) => void;
  deleteRecipe: (id: string) => void;
  addMenuItem: (item: Omit<MenuItem, 'id'>) => void;
  updateMenuItem: (id: string, item: Partial<MenuItem>) => void;
  deleteMenuItem: (id: string) => void;
  adjustStock: (ingredientId: string, quantity: number, type: 'add' | 'deduct' | 'manual', reason: string) => void;
  sellMenuItem: (itemId: string, quantity: number) => void;
}

const AppContext = createContext<AppState | null>(null);

let idCounter = 100;
const genId = () => `id-${++idCounter}`;

export function AppProvider({ children }: { children: ReactNode }) {
  const [ingredients, setIngredients] = useState<Ingredient[]>(sampleIngredients);
  const [recipes, setRecipes] = useState<Recipe[]>(sampleRecipes);
  const [menuItems, setMenuItems] = useState<MenuItem[]>(sampleMenuItems);
  const [stockAdjustments, setStockAdjustments] = useState<StockAdjustment[]>([]);
  const [trainingDocs] = useState<TrainingDocument[]>(sampleTrainingDocs);

  const addIngredient = useCallback((ing: Omit<Ingredient, 'id'>) => {
    setIngredients(prev => [...prev, { ...ing, id: genId() }]);
  }, []);

  const updateIngredient = useCallback((id: string, data: Partial<Ingredient>) => {
    setIngredients(prev => prev.map(i => i.id === id ? { ...i, ...data } : i));
  }, []);

  const deleteIngredient = useCallback((id: string) => {
    setIngredients(prev => prev.filter(i => i.id !== id));
  }, []);

  const addRecipe = useCallback((recipe: Omit<Recipe, 'id'>) => {
    setRecipes(prev => [...prev, { ...recipe, id: genId() }]);
  }, []);

  const updateRecipe = useCallback((id: string, data: Partial<Recipe>) => {
    setRecipes(prev => prev.map(r => r.id === id ? { ...r, ...data } : r));
  }, []);

  const deleteRecipe = useCallback((id: string) => {
    setRecipes(prev => prev.filter(r => r.id !== id));
  }, []);

  const addMenuItem = useCallback((item: Omit<MenuItem, 'id'>) => {
    setMenuItems(prev => [...prev, { ...item, id: genId() }]);
  }, []);

  const updateMenuItem = useCallback((id: string, data: Partial<MenuItem>) => {
    setMenuItems(prev => prev.map(m => m.id === id ? { ...m, ...data } : m));
  }, []);

  const deleteMenuItem = useCallback((id: string) => {
    setMenuItems(prev => prev.filter(m => m.id !== id));
  }, []);

  const adjustStock = useCallback((ingredientId: string, quantity: number, type: 'add' | 'deduct' | 'manual', reason: string) => {
    setIngredients(prev => prev.map(i => {
      if (i.id !== ingredientId) return i;
      let newStock = i.stock;
      if (type === 'add') newStock += quantity;
      else if (type === 'deduct') newStock -= quantity;
      else newStock = quantity;
      return { ...i, stock: Math.max(0, Math.round(newStock * 1000) / 1000) };
    }));
    setStockAdjustments(prev => [...prev, {
      id: genId(), ingredientId, quantity, type, reason, date: new Date().toISOString()
    }]);
  }, []);

  const sellMenuItem = useCallback((itemId: string, quantity: number) => {
    const item = menuItems.find(m => m.id === itemId);
    if (!item) return;
    // Deep resolve: break sub-recipes into base ingredients
    const deductions = resolveMenuItemToIngredients(item, ingredients, recipes, quantity);
    for (const ded of deductions) {
      adjustStock(ded.ingredientId, ded.quantity, 'deduct', `Sold ${quantity}x ${item.name}`);
    }
  }, [menuItems, ingredients, recipes, adjustStock]);

  return (
    <AppContext.Provider value={{
      ingredients, recipes, menuItems, stockAdjustments, trainingDocs,
      addIngredient, updateIngredient, deleteIngredient,
      addRecipe, updateRecipe, deleteRecipe,
      addMenuItem, updateMenuItem, deleteMenuItem,
      adjustStock, sellMenuItem
    }}>
      {children}
    </AppContext.Provider>
  );
}

export function useAppState() {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error('useAppState must be used within AppProvider');
  return ctx;
}
