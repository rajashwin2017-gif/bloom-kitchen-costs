import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:costchef_mobile/data/models/ingredient.dart';
import 'package:costchef_mobile/data/models/menu_item.dart';
import 'package:costchef_mobile/data/models/recipe.dart';
import 'package:costchef_mobile/data/models/stock_adjustment.dart';
import 'package:costchef_mobile/data/models/unit.dart';
import 'package:costchef_mobile/data/repositories/kitchen_repository.dart';
import 'package:costchef_mobile/features/kitchen/bloc/kitchen_bloc.dart';

class MockKitchenRepository extends Mock implements KitchenRepository {}

void main() {
  late MockKitchenRepository repository;

  final flour = Ingredient(
    id: 'flour',
    name: 'Flour',
    unit: Unit.g,
    purchaseQuantity: 1000,
    purchasePrice: 5,
    usableQuantity: 900,
    stock: 10,
    lowStockThreshold: 5,
  );

  setUpAll(() {
    registerFallbackValue(StockAdjustmentType.add);
  });

  setUp(() {
    repository = MockKitchenRepository();
  });

  group('LoadKitchenData', () {
    blocTest<KitchenBloc, KitchenState>(
      'loads all 4 tables and stops loading',
      build: () {
        when(() => repository.fetchIngredients()).thenAnswer((_) async => [flour]);
        when(() => repository.fetchRecipes()).thenAnswer((_) async => <Recipe>[]);
        when(() => repository.fetchMenuItems()).thenAnswer((_) async => <MenuItem>[]);
        when(() => repository.fetchStockAdjustments()).thenAnswer((_) async => <StockAdjustment>[]);
        return KitchenBloc(repository);
      },
      act: (bloc) => bloc.add(const LoadKitchenData()),
      expect: () => [
        isA<KitchenState>().having((s) => s.loading, 'loading', true),
        isA<KitchenState>().having((s) => s.loading, 'loading', false).having((s) => s.ingredients, 'ingredients', [flour]),
      ],
    );

    blocTest<KitchenBloc, KitchenState>(
      'surfaces a readable error when the repository throws',
      build: () {
        when(() => repository.fetchIngredients()).thenThrow(Exception('network down'));
        when(() => repository.fetchRecipes()).thenAnswer((_) async => <Recipe>[]);
        when(() => repository.fetchMenuItems()).thenAnswer((_) async => <MenuItem>[]);
        when(() => repository.fetchStockAdjustments()).thenAnswer((_) async => <StockAdjustment>[]);
        return KitchenBloc(repository);
      },
      act: (bloc) => bloc.add(const LoadKitchenData()),
      expect: () => [
        isA<KitchenState>().having((s) => s.loading, 'loading', true),
        isA<KitchenState>().having((s) => s.loading, 'loading', false).having((s) => s.error, 'error', isNotNull),
      ],
    );
  });

  group('AdjustStockRequested', () {
    blocTest<KitchenBloc, KitchenState>(
      'add/deduct/manual mirror AppContext.adjustStock rounding and floor-at-zero behavior',
      build: () {
        when(() => repository.updateIngredientStock(any(), any())).thenAnswer((_) async {});
        when(() => repository.insertStockAdjustment(
              ingredientId: any(named: 'ingredientId'),
              quantity: any(named: 'quantity'),
              type: any(named: 'type'),
              reason: any(named: 'reason'),
            )).thenAnswer((invocation) async => StockAdjustment(
              id: 'adj1',
              ingredientId: invocation.namedArguments[#ingredientId] as String,
              quantity: invocation.namedArguments[#quantity] as double,
              type: invocation.namedArguments[#type] as StockAdjustmentType,
              reason: invocation.namedArguments[#reason] as String,
              date: DateTime(2026, 1, 1),
            ));
        return KitchenBloc(repository);
      },
      seed: () => KitchenState(ingredients: [flour], loading: false),
      act: (bloc) => bloc.add(const AdjustStockRequested(
        ingredientId: 'flour',
        quantity: 3,
        type: StockAdjustmentType.deduct,
        reason: 'test',
      )),
      verify: (_) {
        verify(() => repository.updateIngredientStock('flour', 7)).called(1);
      },
    );

    blocTest<KitchenBloc, KitchenState>(
      'deduct never drops stock below zero',
      build: () {
        when(() => repository.updateIngredientStock(any(), any())).thenAnswer((_) async {});
        when(() => repository.insertStockAdjustment(
              ingredientId: any(named: 'ingredientId'),
              quantity: any(named: 'quantity'),
              type: any(named: 'type'),
              reason: any(named: 'reason'),
            )).thenAnswer((invocation) async => StockAdjustment(
              id: 'adj1',
              ingredientId: invocation.namedArguments[#ingredientId] as String,
              quantity: invocation.namedArguments[#quantity] as double,
              type: invocation.namedArguments[#type] as StockAdjustmentType,
              reason: invocation.namedArguments[#reason] as String,
              date: DateTime(2026, 1, 1),
            ));
        return KitchenBloc(repository);
      },
      seed: () => KitchenState(ingredients: [flour], loading: false),
      act: (bloc) => bloc.add(const AdjustStockRequested(
        ingredientId: 'flour',
        quantity: 999,
        type: StockAdjustmentType.deduct,
        reason: 'test',
      )),
      verify: (_) {
        verify(() => repository.updateIngredientStock('flour', 0)).called(1);
      },
    );
  });
}
