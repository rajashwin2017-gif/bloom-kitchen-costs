import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/stock_helpers.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/badge_chip.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../data/models/ingredient.dart';
import '../../../data/models/menu_item.dart';
import '../../../data/models/recipe.dart';
import '../../kitchen/bloc/kitchen_bloc.dart';
import '../cubit/stock_ui_cubit.dart';

/// Mirrors the "Record Sale" panel in StockPage.tsx: pick a menu item + qty,
/// preview which ingredients it will deduct (and flag anything that would go
/// low/negative), then confirm.
class RecordSalePanel extends StatelessWidget {
  final List<MenuItem> menuItems;
  final List<Ingredient> ingredients;
  final List<Recipe> recipes;

  const RecordSalePanel({super.key, required this.menuItems, required this.ingredients, required this.recipes});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return BlocBuilder<StockUiCubit, StockUiState>(
      builder: (context, ui) {
        final cubit = context.read<StockUiCubit>();
        final selectedItem = ui.sellItemId == null ? null : menuItems.where((m) => m.id == ui.sellItemId).firstOrNull;
        final preview = (ui.showDeductionPreview && selectedItem != null)
            ? resolveMenuItemToIngredients(selectedItem, ingredients, recipes, ui.sellQty.toDouble())
            : const [];

        return StatCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Record Sale', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  IconButton(icon: const Icon(Icons.close, size: 18), onPressed: cubit.toggleSalePanel),
                ],
              ),
              const SizedBox(height: 8),
              Text('MENU ITEM', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: ui.sellItemId,
                hint: const Text('Select…'),
                items: [for (final m in menuItems) DropdownMenuItem(value: m.id, child: Text(m.name))],
                onChanged: cubit.setSellItem,
              ),
              const SizedBox(height: 12),
              Text('QUANTITY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
              const SizedBox(height: 6),
              Row(
                children: [
                  IconButton.outlined(onPressed: () => cubit.setSellQty(ui.sellQty - 1), icon: const Icon(Icons.remove, size: 16)),
                  const SizedBox(width: 12),
                  Text('${ui.sellQty}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 12),
                  IconButton.outlined(onPressed: () => cubit.setSellQty(ui.sellQty + 1), icon: const Icon(Icons.add, size: 16)),
                ],
              ),
              const SizedBox(height: 14),
              if (ui.sellItemId != null && !ui.showDeductionPreview)
                AppButton.secondary(label: 'Preview Deductions', expand: true, onPressed: cubit.showDeductionPreview),
              if (ui.showDeductionPreview)
                AppButton(
                  label: 'Confirm Sale',
                  icon: Icons.check,
                  expand: true,
                  onPressed: selectedItem == null
                      ? null
                      : () {
                          context.read<KitchenBloc>().add(SellMenuItemRequested(menuItemId: selectedItem.id, quantity: ui.sellQty.toDouble()));
                          cubit.resetAfterSale();
                        },
                ),
              if (ui.showDeductionPreview && preview.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: t.muted.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(kRadius)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Selling ${ui.sellQty}x ${selectedItem?.name} will deduct:',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground)),
                      const SizedBox(height: 8),
                      for (final d in preview)
                        Builder(builder: (context) {
                          final ing = ingredients.where((i) => i.id == d.ingredientId).firstOrNull;
                          final willGoNegative = ing != null && (ing.stock - d.quantity) < 0;
                          final willGoLow = ing != null && !willGoNegative && (ing.stock - d.quantity) <= ing.lowStockThreshold;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(d.ingredientName,
                                            style: TextStyle(fontSize: 13, fontWeight: willGoNegative ? FontWeight.w700 : FontWeight.w400, color: willGoNegative ? t.loss : null),
                                            overflow: TextOverflow.ellipsis),
                                      ),
                                      if (willGoNegative) ...[const SizedBox(width: 6), const BadgeChip(label: 'Insufficient', tone: BadgeTone.danger)],
                                      if (!willGoNegative && willGoLow) ...[const SizedBox(width: 6), const BadgeChip(label: 'Will go low', tone: BadgeTone.warning)],
                                    ],
                                  ),
                                ),
                                Text('-${d.quantity.toStringAsFixed(3)} ${d.unit}',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: willGoNegative ? t.loss : null)),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
