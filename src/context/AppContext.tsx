import React, { createContext, useContext, useState, useEffect, ReactNode, useCallback } from 'react';
import { resolveMenuItemToIngredients } from '@/lib/stockHelpers';
import { Ingredient, Recipe, MenuItem, StockAdjustment, TrainingDocument, RecipeComponent, Unit } from '@/types/restaurant';
import { supabase } from '@/integrations/supabase/client';
import { Json } from '@/integrations/supabase/types';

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
  loading: boolean;
}

const AppContext = createContext<AppState | null>(null);

// DB row → app model mappers
const mapIngredient = (row: any): Ingredient => ({
  id: row.id,
  name: row.name,
  unit: row.unit as Unit,
  purchaseQuantity: Number(row.purchase_quantity),
  purchasePrice: Number(row.purchase_price),
  usableQuantity: Number(row.usable_quantity),
  stock: Number(row.stock),
  lowStockThreshold: Number(row.low_stock_threshold),
});

const mapRecipe = (row: any): Recipe => ({
  id: row.id,
  name: row.name,
  components: (row.components as any[]) || [],
  yieldQuantity: Number(row.yield_quantity),
  yieldUnit: row.yield_unit as Unit,
});

const mapMenuItem = (row: any): MenuItem => ({
  id: row.id,
  name: row.name,
  components: (row.components as any[]) || [],
  sellingPrice: Number(row.selling_price),
  category: row.category,
});

const mapStockAdj = (row: any): StockAdjustment => ({
  id: row.id,
  ingredientId: row.ingredient_id,
  quantity: Number(row.quantity),
  type: row.type as 'add' | 'deduct' | 'manual',
  reason: row.reason,
  date: row.created_at,
});

export function AppProvider({ children }: { children: ReactNode }) {
  const [userId, setUserId] = useState<string | null>(null);
  const [ingredients, setIngredients] = useState<Ingredient[]>([]);
  const [recipes, setRecipes] = useState<Recipe[]>([]);
  const [menuItems, setMenuItems] = useState<MenuItem[]>([]);
  const [stockAdjustments, setStockAdjustments] = useState<StockAdjustment[]>([]);
  const [trainingDocs] = useState<TrainingDocument[]>([]);
  const [loading, setLoading] = useState(true);

  // Load all data on mount
  useEffect(() => {
    const load = async () => {
      const { data: { user } } = await supabase.auth.getUser();
      const currentUserId = user?.id ?? null;
      setUserId(currentUserId);
      if (!currentUserId) {
        setLoading(false);
        return;
      }
      const [ingRes, recRes, miRes, saRes] = await Promise.all([
        supabase.from('ingredients').select('*').eq('user_id', currentUserId),
        supabase.from('recipes').select('*').eq('user_id', currentUserId),
        supabase.from('menu_items').select('*').eq('user_id', currentUserId),
        supabase.from('stock_adjustments').select('*').eq('user_id', currentUserId).order('created_at', { ascending: false }),
      ]);
      if (ingRes.data) setIngredients(ingRes.data.map(mapIngredient));
      if (recRes.data) setRecipes(recRes.data.map(mapRecipe));
      if (miRes.data) setMenuItems(miRes.data.map(mapMenuItem));
      if (saRes.data) setStockAdjustments(saRes.data.map(mapStockAdj));
      setLoading(false);
    };
    load();
  }, []);

  const addIngredient = useCallback(async (ing: Omit<Ingredient, 'id'>) => {
    const { data, error } = await supabase.from('ingredients').insert({
      name: ing.name,
      unit: ing.unit,
      purchase_quantity: ing.purchaseQuantity,
      purchase_price: ing.purchasePrice,
      usable_quantity: ing.usableQuantity,
      stock: ing.stock,
      low_stock_threshold: ing.lowStockThreshold,
      user_id: userId,
    }).select().single();
    if (data && !error) setIngredients(prev => [...prev, mapIngredient(data)]);
  }, [userId]);

  const updateIngredient = useCallback(async (id: string, upd: Partial<Ingredient>) => {
    const dbData: any = {};
    if (upd.name !== undefined) dbData.name = upd.name;
    if (upd.unit !== undefined) dbData.unit = upd.unit;
    if (upd.purchaseQuantity !== undefined) dbData.purchase_quantity = upd.purchaseQuantity;
    if (upd.purchasePrice !== undefined) dbData.purchase_price = upd.purchasePrice;
    if (upd.usableQuantity !== undefined) dbData.usable_quantity = upd.usableQuantity;
    if (upd.stock !== undefined) dbData.stock = upd.stock;
    if (upd.lowStockThreshold !== undefined) dbData.low_stock_threshold = upd.lowStockThreshold;
    const { data, error } = await supabase.from('ingredients').update(dbData).eq('id', id).select().single();
    if (data && !error) setIngredients(prev => prev.map(i => i.id === id ? mapIngredient(data) : i));
  }, []);

  const deleteIngredient = useCallback(async (id: string) => {
    await supabase.from('ingredients').delete().eq('id', id);
    setIngredients(prev => prev.filter(i => i.id !== id));
  }, []);

  const addRecipe = useCallback(async (recipe: Omit<Recipe, 'id'>) => {
    const { data, error } = await supabase.from('recipes').insert({
      name: recipe.name,
      components: recipe.components as unknown as Json,
      yield_quantity: recipe.yieldQuantity,
      yield_unit: recipe.yieldUnit,
      user_id: userId,
    }).select().single();
    if (data && !error) setRecipes(prev => [...prev, mapRecipe(data)]);
  }, [userId]);

  const updateRecipe = useCallback(async (id: string, upd: Partial<Recipe>) => {
    const dbData: any = {};
    if (upd.name !== undefined) dbData.name = upd.name;
    if (upd.components !== undefined) dbData.components = upd.components as unknown as Json;
    if (upd.yieldQuantity !== undefined) dbData.yield_quantity = upd.yieldQuantity;
    if (upd.yieldUnit !== undefined) dbData.yield_unit = upd.yieldUnit;
    const { data, error } = await supabase.from('recipes').update(dbData).eq('id', id).select().single();
    if (data && !error) setRecipes(prev => prev.map(r => r.id === id ? mapRecipe(data) : r));
  }, []);

  const deleteRecipe = useCallback(async (id: string) => {
    await supabase.from('recipes').delete().eq('id', id);
    setRecipes(prev => prev.filter(r => r.id !== id));
  }, []);

  const addMenuItem = useCallback(async (item: Omit<MenuItem, 'id'>) => {
    const { data, error } = await supabase.from('menu_items').insert({
      name: item.name,
      components: item.components as unknown as Json,
      selling_price: item.sellingPrice,
      category: item.category,
      user_id: userId,
    }).select().single();
    if (data && !error) setMenuItems(prev => [...prev, mapMenuItem(data)]);
  }, [userId]);

  const updateMenuItem = useCallback(async (id: string, upd: Partial<MenuItem>) => {
    const dbData: any = {};
    if (upd.name !== undefined) dbData.name = upd.name;
    if (upd.components !== undefined) dbData.components = upd.components as unknown as Json;
    if (upd.sellingPrice !== undefined) dbData.selling_price = upd.sellingPrice;
    if (upd.category !== undefined) dbData.category = upd.category;
    const { data, error } = await supabase.from('menu_items').update(dbData).eq('id', id).select().single();
    if (data && !error) setMenuItems(prev => prev.map(m => m.id === id ? mapMenuItem(data) : m));
  }, []);

  const deleteMenuItem = useCallback(async (id: string) => {
    await supabase.from('menu_items').delete().eq('id', id);
    setMenuItems(prev => prev.filter(m => m.id !== id));
  }, []);

  const adjustStock = useCallback(async (ingredientId: string, quantity: number, type: 'add' | 'deduct' | 'manual', reason: string) => {
    // Calculate new stock
    const ing = ingredients.find(i => i.id === ingredientId);
    if (!ing) return;
    let newStock = ing.stock;
    if (type === 'add') newStock += quantity;
    else if (type === 'deduct') newStock -= quantity;
    else newStock = quantity;
    newStock = Math.max(0, Math.round(newStock * 1000) / 1000);

    // Update stock in DB
    await supabase.from('ingredients').update({ stock: newStock }).eq('id', ingredientId);
    setIngredients(prev => prev.map(i => i.id === ingredientId ? { ...i, stock: newStock } : i));

    // Record adjustment
    const { data } = await supabase.from('stock_adjustments').insert({
      ingredient_id: ingredientId,
      quantity,
      type,
      reason,
      user_id: userId,
    }).select().single();
    if (data) setStockAdjustments(prev => [mapStockAdj(data), ...prev]);
  }, [ingredients, userId]);

  const sellMenuItem = useCallback(async (itemId: string, quantity: number) => {
    const item = menuItems.find(m => m.id === itemId);
    if (!item) return;
    const deductions = resolveMenuItemToIngredients(item, ingredients, recipes, quantity);
    for (const ded of deductions) {
      await adjustStock(ded.ingredientId, ded.quantity, 'deduct', `Sold ${quantity}x ${item.name}`);
    }
  }, [menuItems, ingredients, recipes, adjustStock]);

  return (
    <AppContext.Provider value={{
      ingredients, recipes, menuItems, stockAdjustments, trainingDocs,
      addIngredient, updateIngredient, deleteIngredient,
      addRecipe, updateRecipe, deleteRecipe,
      addMenuItem, updateMenuItem, deleteMenuItem,
      adjustStock, sellMenuItem, loading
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
