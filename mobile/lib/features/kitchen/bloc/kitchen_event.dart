part of 'kitchen_bloc.dart';

sealed class KitchenEvent extends Equatable {
  const KitchenEvent();

  @override
  List<Object?> get props => [];
}

class LoadKitchenData extends KitchenEvent {
  const LoadKitchenData();
}

class AddIngredientRequested extends KitchenEvent {
  final Ingredient draft;
  const AddIngredientRequested(this.draft);
  @override
  List<Object?> get props => [draft];
}

class UpdateIngredientRequested extends KitchenEvent {
  final String id;
  final Map<String, dynamic> patch;
  const UpdateIngredientRequested(this.id, this.patch);
  @override
  List<Object?> get props => [id, patch];
}

class DeleteIngredientRequested extends KitchenEvent {
  final String id;
  const DeleteIngredientRequested(this.id);
  @override
  List<Object?> get props => [id];
}

class AddRecipeRequested extends KitchenEvent {
  final Recipe draft;
  const AddRecipeRequested(this.draft);
  @override
  List<Object?> get props => [draft];
}

class UpdateRecipeRequested extends KitchenEvent {
  final String id;
  final Map<String, dynamic> patch;
  const UpdateRecipeRequested(this.id, this.patch);
  @override
  List<Object?> get props => [id, patch];
}

class DeleteRecipeRequested extends KitchenEvent {
  final String id;
  const DeleteRecipeRequested(this.id);
  @override
  List<Object?> get props => [id];
}

class AddMenuItemRequested extends KitchenEvent {
  final MenuItem draft;
  const AddMenuItemRequested(this.draft);
  @override
  List<Object?> get props => [draft];
}

class UpdateMenuItemRequested extends KitchenEvent {
  final String id;
  final Map<String, dynamic> patch;
  const UpdateMenuItemRequested(this.id, this.patch);
  @override
  List<Object?> get props => [id, patch];
}

class DeleteMenuItemRequested extends KitchenEvent {
  final String id;
  const DeleteMenuItemRequested(this.id);
  @override
  List<Object?> get props => [id];
}

class AdjustStockRequested extends KitchenEvent {
  final String ingredientId;
  final double quantity;
  final StockAdjustmentType type;
  final String reason;
  const AdjustStockRequested({
    required this.ingredientId,
    required this.quantity,
    required this.type,
    required this.reason,
  });
  @override
  List<Object?> get props => [ingredientId, quantity, type, reason];
}

class SellMenuItemRequested extends KitchenEvent {
  final String menuItemId;
  final double quantity;
  const SellMenuItemRequested({required this.menuItemId, required this.quantity});
  @override
  List<Object?> get props => [menuItemId, quantity];
}

class KitchenMessageCleared extends KitchenEvent {
  const KitchenMessageCleared();
}

/// Bulk import events. Each carries domain objects already parsed from a CSV
/// by the calling page. Rows whose `name` matches an existing record
/// (case-insensitive) update that record; the rest are inserted.
class ImportIngredientsRequested extends KitchenEvent {
  final List<Ingredient> items;
  const ImportIngredientsRequested(this.items);
  @override
  List<Object?> get props => [items];
}

class ImportRecipesRequested extends KitchenEvent {
  final List<Recipe> items;
  const ImportRecipesRequested(this.items);
  @override
  List<Object?> get props => [items];
}

class ImportMenuItemsRequested extends KitchenEvent {
  final List<MenuItem> items;
  const ImportMenuItemsRequested(this.items);
  @override
  List<Object?> get props => [items];
}
