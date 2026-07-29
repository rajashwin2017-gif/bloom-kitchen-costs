import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/ingredient.dart';
import '../../../data/models/menu_item.dart';
import '../../../data/models/recipe.dart';
import '../../../data/models/stock_adjustment.dart';
import '../../../data/repositories/kitchen_repository.dart';
import '../../../core/utils/error_messages.dart';
import '../../../core/utils/stock_helpers.dart';

part 'kitchen_event.dart';
part 'kitchen_state.dart';

/// Single shared domain-data bloc — a direct BLoC translation of
/// AppContext.tsx. Dashboard, Stock, and SellMenuItemRequested all need
/// cross-entity reads (ingredients + recipes + menu items together), so one
/// bloc holding the whole kitchen dataset avoids manual cross-bloc
/// synchronization that splitting into 4 blocs would otherwise require.
class KitchenBloc extends Bloc<KitchenEvent, KitchenState> {
  final KitchenRepository _repository;

  KitchenBloc(this._repository) : super(const KitchenState()) {
    on<LoadKitchenData>(_onLoad);
    on<AddIngredientRequested>(_onAddIngredient);
    on<UpdateIngredientRequested>(_onUpdateIngredient);
    on<DeleteIngredientRequested>(_onDeleteIngredient);
    on<AddRecipeRequested>(_onAddRecipe);
    on<UpdateRecipeRequested>(_onUpdateRecipe);
    on<DeleteRecipeRequested>(_onDeleteRecipe);
    on<AddMenuItemRequested>(_onAddMenuItem);
    on<UpdateMenuItemRequested>(_onUpdateMenuItem);
    on<DeleteMenuItemRequested>(_onDeleteMenuItem);
    on<AdjustStockRequested>(_onAdjustStock);
    on<SellMenuItemRequested>(_onSellMenuItem);
    on<KitchenMessageCleared>((event, emit) => emit(state.copyWith(clearError: true, clearSuccess: true)));
  }

  Future<void> _onLoad(LoadKitchenData event, Emitter<KitchenState> emit) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final results = await Future.wait([
        _repository.fetchIngredients(),
        _repository.fetchRecipes(),
        _repository.fetchMenuItems(),
        _repository.fetchStockAdjustments(),
      ]);
      emit(state.copyWith(
        ingredients: results[0] as List<Ingredient>,
        recipes: results[1] as List<Recipe>,
        menuItems: results[2] as List<MenuItem>,
        stockAdjustments: results[3] as List<StockAdjustment>,
        loading: false,
      ));
    } catch (e) {
      emit(state.copyWith(loading: false, error: 'Failed to load kitchen data. ${friendlyErrorMessage(e)}'));
    }
  }

  Future<void> _onAddIngredient(AddIngredientRequested event, Emitter<KitchenState> emit) async {
    try {
      final created = await _repository.addIngredient(event.draft);
      emit(state.copyWith(ingredients: [...state.ingredients, created], successMessage: 'Ingredient added.', clearError: true));
    } catch (e) {
      emit(state.copyWith(error: 'Could not add ingredient. ${friendlyErrorMessage(e)}', clearSuccess: true));
    }
  }

  Future<void> _onUpdateIngredient(UpdateIngredientRequested event, Emitter<KitchenState> emit) async {
    try {
      final updated = await _repository.updateIngredient(event.id, event.patch);
      emit(state.copyWith(
        ingredients: [for (final i in state.ingredients) if (i.id == event.id) updated else i],
        successMessage: 'Ingredient updated.',
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(error: 'Could not update ingredient. ${friendlyErrorMessage(e)}', clearSuccess: true));
    }
  }

  Future<void> _onDeleteIngredient(DeleteIngredientRequested event, Emitter<KitchenState> emit) async {
    try {
      await _repository.deleteIngredient(event.id);
      emit(state.copyWith(
        ingredients: state.ingredients.where((i) => i.id != event.id).toList(),
        successMessage: 'Ingredient deleted.',
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(error: 'Could not delete ingredient. ${friendlyErrorMessage(e)}', clearSuccess: true));
    }
  }

  Future<void> _onAddRecipe(AddRecipeRequested event, Emitter<KitchenState> emit) async {
    try {
      final created = await _repository.addRecipe(event.draft);
      emit(state.copyWith(recipes: [...state.recipes, created], successMessage: 'Recipe added.', clearError: true));
    } catch (e) {
      emit(state.copyWith(error: 'Could not add recipe. ${friendlyErrorMessage(e)}', clearSuccess: true));
    }
  }

  Future<void> _onUpdateRecipe(UpdateRecipeRequested event, Emitter<KitchenState> emit) async {
    try {
      final updated = await _repository.updateRecipe(event.id, event.patch);
      emit(state.copyWith(
        recipes: [for (final r in state.recipes) if (r.id == event.id) updated else r],
        successMessage: 'Recipe updated.',
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(error: 'Could not update recipe. ${friendlyErrorMessage(e)}', clearSuccess: true));
    }
  }

  Future<void> _onDeleteRecipe(DeleteRecipeRequested event, Emitter<KitchenState> emit) async {
    try {
      await _repository.deleteRecipe(event.id);
      emit(state.copyWith(
        recipes: state.recipes.where((r) => r.id != event.id).toList(),
        successMessage: 'Recipe deleted.',
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(error: 'Could not delete recipe. ${friendlyErrorMessage(e)}', clearSuccess: true));
    }
  }

  Future<void> _onAddMenuItem(AddMenuItemRequested event, Emitter<KitchenState> emit) async {
    try {
      final created = await _repository.addMenuItem(event.draft);
      emit(state.copyWith(menuItems: [...state.menuItems, created], successMessage: 'Menu item added.', clearError: true));
    } catch (e) {
      emit(state.copyWith(error: 'Could not add menu item. ${friendlyErrorMessage(e)}', clearSuccess: true));
    }
  }

  Future<void> _onUpdateMenuItem(UpdateMenuItemRequested event, Emitter<KitchenState> emit) async {
    try {
      final updated = await _repository.updateMenuItem(event.id, event.patch);
      emit(state.copyWith(
        menuItems: [for (final m in state.menuItems) if (m.id == event.id) updated else m],
        successMessage: 'Menu item updated.',
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(error: 'Could not update menu item. ${friendlyErrorMessage(e)}', clearSuccess: true));
    }
  }

  Future<void> _onDeleteMenuItem(DeleteMenuItemRequested event, Emitter<KitchenState> emit) async {
    try {
      await _repository.deleteMenuItem(event.id);
      emit(state.copyWith(
        menuItems: state.menuItems.where((m) => m.id != event.id).toList(),
        successMessage: 'Menu item deleted.',
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(error: 'Could not delete menu item. ${friendlyErrorMessage(e)}', clearSuccess: true));
    }
  }

  Future<void> _onAdjustStock(AdjustStockRequested event, Emitter<KitchenState> emit) async {
    final ok = await _applyStockAdjustment(
      emit,
      ingredientId: event.ingredientId,
      quantity: event.quantity,
      type: event.type,
      reason: event.reason,
    );
    if (ok) emit(state.copyWith(successMessage: 'Stock updated.', clearError: true));
  }

  /// Mirrors `adjustStock` in AppContext.tsx: compute new stock, persist it,
  /// then record a stock_adjustments row. Returns whether it succeeded, so
  /// callers that batch several adjustments (e.g. selling a menu item) can
  /// decide when it's safe to show a single combined success message.
  Future<bool> _applyStockAdjustment(
    Emitter<KitchenState> emit, {
    required String ingredientId,
    required double quantity,
    required StockAdjustmentType type,
    required String reason,
  }) async {
    final ing = state.ingredients.where((i) => i.id == ingredientId).firstOrNull;
    if (ing == null) return false;

    double newStock = ing.stock;
    if (type == StockAdjustmentType.add) {
      newStock += quantity;
    } else if (type == StockAdjustmentType.deduct) {
      newStock -= quantity;
    } else {
      newStock = quantity;
    }
    newStock = ((newStock < 0 ? 0 : newStock) * 1000).round() / 1000;

    try {
      await _repository.updateIngredientStock(ingredientId, newStock);
      emit(state.copyWith(
        ingredients: [
          for (final i in state.ingredients)
            if (i.id == ingredientId) i.copyWith(stock: newStock) else i,
        ],
      ));

      final adjustment = await _repository.insertStockAdjustment(
        ingredientId: ingredientId,
        quantity: quantity,
        type: type,
        reason: reason,
      );
      emit(state.copyWith(stockAdjustments: [adjustment, ...state.stockAdjustments]));
      return true;
    } catch (e) {
      emit(state.copyWith(error: 'Could not adjust stock. ${friendlyErrorMessage(e)}', clearSuccess: true));
      return false;
    }
  }

  Future<void> _onSellMenuItem(SellMenuItemRequested event, Emitter<KitchenState> emit) async {
    final item = state.menuItems.where((m) => m.id == event.menuItemId).firstOrNull;
    if (item == null) {
      emit(state.copyWith(error: 'Could not find that menu item.', clearSuccess: true));
      return;
    }

    final deductions = resolveMenuItemToIngredients(item, state.ingredients, state.recipes, event.quantity);
    var allOk = true;
    for (final d in deductions) {
      final ok = await _applyStockAdjustment(
        emit,
        ingredientId: d.ingredientId,
        quantity: d.quantity,
        type: StockAdjustmentType.deduct,
        reason: 'Sold ${event.quantity.toInt()}x ${item.name}',
      );
      if (!ok) allOk = false;
    }
    if (allOk && deductions.isNotEmpty) {
      emit(state.copyWith(successMessage: 'Sale recorded.', clearError: true));
    }
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
