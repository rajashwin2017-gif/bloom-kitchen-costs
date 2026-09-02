part of 'kitchen_bloc.dart';

class KitchenState extends Equatable {
  final List<Ingredient> ingredients;
  final List<Recipe> recipes;
  final List<MenuItem> menuItems;
  final List<StockAdjustment> stockAdjustments;
  final bool loading;
  final String? error;
  final String? successMessage;

  /// 0.0–1.0 while a CSV import is running (drives the app-bar progress bar),
  /// `null` when no import is in progress.
  final double? importProgress;

  const KitchenState({
    this.ingredients = const [],
    this.recipes = const [],
    this.menuItems = const [],
    this.stockAdjustments = const [],
    this.loading = true,
    this.error,
    this.successMessage,
    this.importProgress,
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
    double? importProgress,
    bool clearImportProgress = false,
  }) {
    return KitchenState(
      ingredients: ingredients ?? this.ingredients,
      recipes: recipes ?? this.recipes,
      menuItems: menuItems ?? this.menuItems,
      stockAdjustments: stockAdjustments ?? this.stockAdjustments,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
      importProgress: clearImportProgress ? null : (importProgress ?? this.importProgress),
    );
  }

  @override
  List<Object?> get props =>
      [ingredients, recipes, menuItems, stockAdjustments, loading, error, successMessage, importProgress];
}
