part of 'kitchen_bloc.dart';

class KitchenState extends Equatable {
  final List<Ingredient> ingredients;
  final List<Recipe> recipes;
  final List<MenuItem> menuItems;
  final List<StockAdjustment> stockAdjustments;
  final bool loading;
  final String? error;
  final String? successMessage;

  const KitchenState({
    this.ingredients = const [],
    this.recipes = const [],
    this.menuItems = const [],
    this.stockAdjustments = const [],
    this.loading = true,
    this.error,
    this.successMessage,
  });

  KitchenState copyWith({
    List<Ingredient>? ingredients,
    List<Recipe>? recipes,
    List<MenuItem>? menuItems,
    List<StockAdjustment>? stockAdjustments,
    bool? loading,
    String? error,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return KitchenState(
      ingredients: ingredients ?? this.ingredients,
      recipes: recipes ?? this.recipes,
      menuItems: menuItems ?? this.menuItems,
      stockAdjustments: stockAdjustments ?? this.stockAdjustments,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props =>
      [ingredients, recipes, menuItems, stockAdjustments, loading, error, successMessage];
}
