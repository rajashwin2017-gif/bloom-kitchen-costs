import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/recipe.dart';
import '../../../data/models/recipe_component.dart';
import '../../../data/models/unit.dart';

class RecipeFormState extends Equatable {
  final String name;
  final double yieldQuantity;
  final Unit yieldUnit;
  final List<RecipeComponent> components;

  const RecipeFormState({
    this.name = '',
    this.yieldQuantity = 0,
    this.yieldUnit = Unit.kg,
    this.components = const [],
  });

  RecipeFormState copyWith({
    String? name,
    double? yieldQuantity,
    Unit? yieldUnit,
    List<RecipeComponent>? components,
  }) {
    return RecipeFormState(
      name: name ?? this.name,
      yieldQuantity: yieldQuantity ?? this.yieldQuantity,
      yieldUnit: yieldUnit ?? this.yieldUnit,
      components: components ?? this.components,
    );
  }

  @override
  List<Object?> get props => [name, yieldQuantity, yieldUnit, components];
}

/// Manages the in-progress recipe builder (name / yield / component list) —
/// a BLoC translation of the cluster of `useState` calls at the top of
/// RecipesPage.tsx.
class RecipeFormCubit extends Cubit<RecipeFormState> {
  RecipeFormCubit() : super(const RecipeFormState());

  void loadRecipe(Recipe recipe) {
    emit(RecipeFormState(
      name: recipe.name,
      yieldQuantity: recipe.yieldQuantity,
      yieldUnit: recipe.yieldUnit,
      components: List.of(recipe.components),
    ));
  }

  void setName(String name) => emit(state.copyWith(name: name));

  void setYieldQuantity(double qty) => emit(state.copyWith(yieldQuantity: qty));

  void setYieldUnit(Unit unit) => emit(state.copyWith(yieldUnit: unit));

  void addComponent(ComponentType type, String id, Unit? baseUnit) {
    if (state.components.any((c) => c.id == id && c.type == type)) return;
    emit(state.copyWith(components: [
      ...state.components,
      RecipeComponent(type: type, id: id, quantity: 0, usageUnit: baseUnit),
    ]));
  }

  void updateComponentQuantity(int index, double quantity) {
    final updated = [...state.components];
    updated[index] = updated[index].copyWith(quantity: quantity);
    emit(state.copyWith(components: updated));
  }

  void updateComponentUnit(int index, Unit unit) {
    final updated = [...state.components];
    updated[index] = updated[index].copyWith(usageUnit: unit);
    emit(state.copyWith(components: updated));
  }

  void removeComponent(int index) {
    final updated = [...state.components]..removeAt(index);
    emit(state.copyWith(components: updated));
  }

  Recipe toRecipe({String id = ''}) => Recipe(
        id: id,
        name: state.name,
        components: state.components,
        yieldQuantity: state.yieldQuantity,
        yieldUnit: state.yieldUnit,
      );
}
