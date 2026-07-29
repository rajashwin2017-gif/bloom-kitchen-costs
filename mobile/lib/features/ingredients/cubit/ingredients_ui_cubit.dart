import 'package:flutter_bloc/flutter_bloc.dart';

/// Purely local UI state for the Ingredients screen (which card is expanded)
/// — mirrors the `expandedId` useState in IngredientsPage.tsx.
class IngredientsUiCubit extends Cubit<String?> {
  IngredientsUiCubit() : super(null);

  void toggle(String id) => emit(state == id ? null : id);
}
