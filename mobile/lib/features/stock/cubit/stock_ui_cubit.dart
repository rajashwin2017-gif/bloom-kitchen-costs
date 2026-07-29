import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/stock_helpers.dart';
import '../../../data/models/stock_adjustment.dart';

class StockUiState extends Equatable {
  final String search;
  final AlertLevel? filterLevel; // null == "all"
  final String? adjustingId;
  final StockAdjustmentType adjustType;
  final bool showSale;
  final String? sellItemId;
  final int sellQty;
  final bool showDeductionPreview;

  const StockUiState({
    this.search = '',
    this.filterLevel,
    this.adjustingId,
    this.adjustType = StockAdjustmentType.add,
    this.showSale = false,
    this.sellItemId,
    this.sellQty = 1,
    this.showDeductionPreview = false,
  });

  StockUiState copyWith({
    String? search,
    AlertLevel? filterLevel,
    bool clearFilter = false,
    String? adjustingId,
    bool clearAdjusting = false,
    StockAdjustmentType? adjustType,
    bool? showSale,
    String? sellItemId,
    bool clearSellItem = false,
    int? sellQty,
    bool? showDeductionPreview,
  }) {
    return StockUiState(
      search: search ?? this.search,
      filterLevel: clearFilter ? null : (filterLevel ?? this.filterLevel),
      adjustingId: clearAdjusting ? null : (adjustingId ?? this.adjustingId),
      adjustType: adjustType ?? this.adjustType,
      showSale: showSale ?? this.showSale,
      sellItemId: clearSellItem ? null : (sellItemId ?? this.sellItemId),
      sellQty: sellQty ?? this.sellQty,
      showDeductionPreview: showDeductionPreview ?? this.showDeductionPreview,
    );
  }

  @override
  List<Object?> get props =>
      [search, filterLevel, adjustingId, adjustType, showSale, sellItemId, sellQty, showDeductionPreview];
}

/// BLoC translation of the ~10 `useState` calls at the top of
/// StockPage.tsx (search, filter, which card is mid-adjust, the sale panel).
class StockUiCubit extends Cubit<StockUiState> {
  StockUiCubit() : super(const StockUiState());

  void setSearch(String value) => emit(state.copyWith(search: value));

  void setFilterLevel(AlertLevel? level) =>
      level == null ? emit(state.copyWith(clearFilter: true)) : emit(state.copyWith(filterLevel: level));

  void startAdjusting(String ingredientId) =>
      emit(state.copyWith(adjustingId: ingredientId, adjustType: StockAdjustmentType.add));

  void cancelAdjusting() => emit(state.copyWith(clearAdjusting: true));

  void setAdjustType(StockAdjustmentType type) => emit(state.copyWith(adjustType: type));

  void toggleSalePanel() {
    if (state.showSale) {
      emit(state.copyWith(showSale: false, showDeductionPreview: false));
    } else {
      emit(state.copyWith(showSale: true));
    }
  }

  void setSellItem(String? itemId) => emit(state.copyWith(
        sellItemId: itemId,
        clearSellItem: itemId == null,
        showDeductionPreview: false,
      ));

  void setSellQty(int qty) => emit(state.copyWith(sellQty: qty < 1 ? 1 : qty));

  void showDeductionPreview() => emit(state.copyWith(showDeductionPreview: true));

  void resetAfterSale() => emit(state.copyWith(
        sellQty: 1,
        showDeductionPreview: false,
        showSale: false,
        clearSellItem: true,
      ));
}
