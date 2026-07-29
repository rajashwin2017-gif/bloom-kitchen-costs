import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/menu_item.dart';
import '../../../data/models/recipe_component.dart';
import '../../../data/models/unit.dart';

class MenuItemFormState extends Equatable {
  final String name;
  final double sellingPrice;
  final String category;
  final List<RecipeComponent> components;

  const MenuItemFormState({
    this.name = '',
    this.sellingPrice = 0,
    this.category = '',
    this.components = const [],
  });

  MenuItemFormState copyWith({
    String? name,
    double? sellingPrice,
    String? category,
    List<RecipeComponent>? components,
  }) {
    return MenuItemFormState(
      name: name ?? this.name,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      category: category ?? this.category,
      components: components ?? this.components,
    );
  }

  @override
  List<Object?> get props => [name, sellingPrice, category, components];
}

/// BLoC translation of the `useState` cluster at the top of
/// MenuItemsPage.tsx — same shape as RecipeFormCubit.
class MenuItemFormCubit extends Cubit<MenuItemFormState> {
  MenuItemFormCubit() : super(const MenuItemFormState());

  void loadMenuItem(MenuItem item) {
    emit(MenuItemFormState(
      name: item.name,
      sellingPrice: item.sellingPrice,
      category: item.category,
      components: List.of(item.components),
    ));
  }

  void setName(String name) => emit(state.copyWith(name: name));
  void setSellingPrice(double price) => emit(state.copyWith(sellingPrice: price));
  void setCategory(String category) => emit(state.copyWith(category: category));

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

  MenuItem toMenuItem({String id = ''}) => MenuItem(
        id: id,
        name: state.name,
        components: state.components,
        sellingPrice: state.sellingPrice,
        category: state.category,
      );
}
