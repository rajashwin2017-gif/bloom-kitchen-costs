import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/ingredient.dart';
import '../models/menu_item.dart';
import '../models/recipe.dart';
import '../models/stock_adjustment.dart';

/// Talks to the same 4 Supabase tables the website's `AppContext.tsx` uses
/// (`ingredients`, `recipes`, `menu_items`, `stock_adjustments`). No new
/// backend, no new tables — this is a 1:1 port of the `supabase.from(...)`
/// calls in AppContext into a dedicated repository class.
class KitchenRepository {
  final SupabaseClient _client;

  KitchenRepository(this._client);

  String get _userId => _client.auth.currentUser!.id;

  // ── Ingredients ──────────────────────────────────────────────

  Future<List<Ingredient>> fetchIngredients() async {
    final rows = await _client.from('ingredients').select();
    return rows.map((r) => Ingredient.fromJson(r)).toList();
  }

  Future<Ingredient> addIngredient(Ingredient ingredient) async {
    final row = await _client.from('ingredients')
        .insert({...ingredient.toInsertJson(), 'user_id': _userId})
        .select()
        .single();
    return Ingredient.fromJson(row);
  }

  Future<Ingredient> updateIngredient(String id, Map<String, dynamic> patch) async {
    final row = await _client.from('ingredients').update(patch).eq('id', id).select().single();
    return Ingredient.fromJson(row);
  }

  Future<void> deleteIngredient(String id) async {
    await _client.from('ingredients').delete().eq('id', id);
  }

  Future<void> updateIngredientStock(String id, double newStock) async {
    await _client.from('ingredients').update({'stock': newStock}).eq('id', id);
  }

  // ── Recipes ──────────────────────────────────────────────────

  Future<List<Recipe>> fetchRecipes() async {
    final rows = await _client.from('recipes').select();
    return rows.map((r) => Recipe.fromJson(r)).toList();
  }

  Future<Recipe> addRecipe(Recipe recipe) async {
    final row = await _client.from('recipes')
        .insert({...recipe.toInsertJson(), 'user_id': _userId})
        .select()
        .single();
    return Recipe.fromJson(row);
  }

  Future<Recipe> updateRecipe(String id, Map<String, dynamic> patch) async {
    final row = await _client.from('recipes').update(patch).eq('id', id).select().single();
    return Recipe.fromJson(row);
  }

  Future<void> deleteRecipe(String id) async {
    await _client.from('recipes').delete().eq('id', id);
  }

  // ── Menu items ───────────────────────────────────────────────

  Future<List<MenuItem>> fetchMenuItems() async {
    final rows = await _client.from('menu_items').select();
    return rows.map((r) => MenuItem.fromJson(r)).toList();
  }

  Future<MenuItem> addMenuItem(MenuItem item) async {
    final row = await _client.from('menu_items')
        .insert({...item.toInsertJson(), 'user_id': _userId})
        .select()
        .single();
    return MenuItem.fromJson(row);
  }

  Future<MenuItem> updateMenuItem(String id, Map<String, dynamic> patch) async {
    final row = await _client.from('menu_items').update(patch).eq('id', id).select().single();
    return MenuItem.fromJson(row);
  }

  Future<void> deleteMenuItem(String id) async {
    await _client.from('menu_items').delete().eq('id', id);
  }

  // ── Stock adjustments ────────────────────────────────────────

  Future<List<StockAdjustment>> fetchStockAdjustments() async {
    final rows = await _client.from('stock_adjustments').select().order('created_at', ascending: false);
    return rows.map((r) => StockAdjustment.fromJson(r)).toList();
  }

  Future<StockAdjustment> insertStockAdjustment({
    required String ingredientId,
    required double quantity,
    required StockAdjustmentType type,
    required String reason,
  }) async {
    final row = await _client
        .from('stock_adjustments')
        .insert({
          'ingredient_id': ingredientId,
          'quantity': quantity,
          'type': type.value,
          'reason': reason,
          'user_id': _userId,
        })
        .select()
        .single();
    return StockAdjustment.fromJson(row);
  }
}
