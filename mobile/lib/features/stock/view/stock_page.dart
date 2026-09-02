import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cost_engine.dart';
import '../../../core/utils/stock_helpers.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/badge_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../data/models/ingredient.dart';
import '../../../data/models/stock_adjustment.dart';
import '../../../data/models/unit.dart';
import '../../kitchen/bloc/kitchen_bloc.dart';
import '../cubit/stock_ui_cubit.dart';
import 'ingredient_stock_card.dart';
import 'record_sale_panel.dart';

class StockPage extends StatelessWidget {
  const StockPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StockUiCubit(),
      child: const _StockView(),
    );
  }
}

class _StockView extends StatelessWidget {
  const _StockView();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock'),
        actions: [
          BlocBuilder<StockUiCubit, StockUiState>(
            buildWhen: (p, c) => p.showSale != c.showSale,
            builder: (context, ui) => TextButton.icon(
              onPressed: context.read<StockUiCubit>().toggleSalePanel,
              icon: const Icon(Icons.shopping_cart_outlined, size: 18),
              label: const Text('Sale'),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<KitchenBloc, KitchenState>(
        builder: (context, state) {
          if (state.loading) return const Center(child: CircularProgressIndicator());

          double totalValue = 0, totalWastage = 0;
          int criticalCount = 0, warningCount = 0;
          for (final ing in state.ingredients) {
            final c = getIngredientCost(ing);
            totalValue += c.costPerUsableUnit * ing.stock;
            totalWastage += c.wastageLoss;
            final level = getAlertLevel(ing.stock, ing.lowStockThreshold);
            if (level == AlertLevel.critical) criticalCount++;
            if (level == AlertLevel.warning) warningCount++;
          }
          final criticalItems = state.ingredients.where((i) => getAlertLevel(i.stock, i.lowStockThreshold) == AlertLevel.critical).toList();

          return RefreshIndicator(
            onRefresh: () async => context.read<KitchenBloc>().add(const LoadKitchenData()),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + AppShell.bottomContentInset(context)),
              children: [
                Text('${state.ingredients.length} ingredients tracked', style: TextStyle(color: t.mutedForeground, fontSize: 12)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.7,
                  children: [
                    _SummaryTile(icon: Icons.inventory_2_outlined, label: 'Total Stock Value', value: formatCurrency(totalValue)),
                    _SummaryTile(icon: Icons.warning_amber_rounded, label: 'Critical Items', value: '$criticalCount', alertColor: criticalCount > 0 ? t.loss : null),
                    _SummaryTile(icon: Icons.warning_amber_rounded, label: 'Warning Items', value: '$warningCount', alertColor: warningCount > 0 ? t.warning : null),
                    _SummaryTile(icon: Icons.trending_down, label: 'Wastage Cost', value: formatCurrency(totalWastage)),
                  ],
                ),
                if (criticalItems.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      border: Border.all(color: t.loss.withValues(alpha: 0.3)),
                      color: t.loss.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(kRadius + 4),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.warning_amber_rounded, size: 16, color: t.loss),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${criticalItems.length} critical item${criticalItems.length > 1 ? 's' : ''} — immediate restocking needed',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: t.loss),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [for (final i in criticalItems) BadgeChip(label: '${i.name}: ${i.stock} ${i.unit.value}', tone: BadgeTone.danger)],
                        ),
                      ],
                    ),
                  ),
                ],
                BlocBuilder<StockUiCubit, StockUiState>(
                  buildWhen: (p, c) => p.showSale != c.showSale || p.sellItemId != c.sellItemId || p.sellQty != c.sellQty || p.showDeductionPreview != c.showDeductionPreview,
                  builder: (context, ui) {
                    if (!ui.showSale) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: RecordSalePanel(menuItems: state.menuItems, ingredients: state.ingredients, recipes: state.recipes),
                    );
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: context.read<StockUiCubit>().setSearch,
                  decoration: const InputDecoration(hintText: 'Search ingredients…', prefixIcon: Icon(Icons.search, size: 18)),
                ),
                const SizedBox(height: 10),
                BlocBuilder<StockUiCubit, StockUiState>(
                  buildWhen: (p, c) => p.filterLevel != c.filterLevel,
                  builder: (context, ui) {
                    final cubit = context.read<StockUiCubit>();
                    Widget filterChip(String label, AlertLevel? level, int? count) {
                      final selected = ui.filterLevel == level;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(count != null && count > 0 ? '$label ($count)' : label),
                          selected: selected,
                          onSelected: (_) => cubit.setFilterLevel(level),
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        filterChip('All', null, null),
                        filterChip('Critical', AlertLevel.critical, criticalCount),
                        filterChip('Warning', AlertLevel.warning, warningCount),
                        filterChip('Healthy', AlertLevel.healthy, null),
                      ]),
                    );
                  },
                ),
                const SizedBox(height: 14),
                BlocBuilder<StockUiCubit, StockUiState>(
                  buildWhen: (p, c) => p.search != c.search || p.filterLevel != c.filterLevel,
                  builder: (context, ui) {
                    var list = [...state.ingredients];
                    if (ui.search.isNotEmpty) {
                      final q = ui.search.toLowerCase();
                      list = list.where((i) => i.name.toLowerCase().contains(q)).toList();
                    }
                    if (ui.filterLevel != null) {
                      list = list.where((i) => getAlertLevel(i.stock, i.lowStockThreshold) == ui.filterLevel).toList();
                    }
                    list.sort((a, b) {
                      const order = {AlertLevel.critical: 0, AlertLevel.warning: 1, AlertLevel.healthy: 2};
                      final aLevel = getAlertLevel(a.stock, a.lowStockThreshold);
                      final bLevel = getAlertLevel(b.stock, b.lowStockThreshold);
                      if (order[aLevel] != order[bLevel]) return order[aLevel]!.compareTo(order[bLevel]!);
                      final aRatio = a.lowStockThreshold > 0 ? a.stock / a.lowStockThreshold : 999.0;
                      final bRatio = b.lowStockThreshold > 0 ? b.stock / b.lowStockThreshold : 999.0;
                      return aRatio.compareTo(bRatio);
                    });

                    if (list.isEmpty) return const EmptyState(message: 'No ingredients match your search.');

                    return Column(
                      children: [
                        for (final Ingredient ing in list) ...[
                          IngredientStockCard(ingredient: ing),
                          const SizedBox(height: 10),
                        ],
                      ],
                    );
                  },
                ),
                if (state.stockAdjustments.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  StatCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Recent Activity', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            Text('${state.stockAdjustments.length} total', style: TextStyle(fontSize: 10, color: t.mutedForeground)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (final adj in state.stockAdjustments.take(8)) _ActivityRow(adjustment: adj, ingredients: state.ingredients),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? alertColor;

  const _SummaryTile({required this.icon, required this.label, required this.value, this.alertColor});

  @override
  Widget build(BuildContext context) {
    return StatCard(
      padding: const EdgeInsets.all(12),
      ringColor: alertColor?.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(children: [
            Icon(icon, size: 14, color: alertColor ?? context.tokens.mutedForeground),
            const SizedBox(width: 6),
            Expanded(child: Text(label, style: TextStyle(fontSize: 10, color: context.tokens.mutedForeground), overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: alertColor)),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final StockAdjustment adjustment;
  final List<Ingredient> ingredients;
  const _ActivityRow({required this.adjustment, required this.ingredients});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Ingredient? ing;
    for (final i in ingredients) {
      if (i.id == adjustment.ingredientId) {
        ing = i;
        break;
      }
    }
    final isAdd = adjustment.type == StockAdjustmentType.add;
    final isDeduct = adjustment.type == StockAdjustmentType.deduct;
    final color = isAdd ? t.profit : (isDeduct ? t.loss : t.mutedForeground);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(width: 6, height: 6, margin: const EdgeInsets.only(right: 10), decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ing?.name ?? 'Unknown', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text(adjustment.reason, style: TextStyle(fontSize: 10, color: t.mutedForeground), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${isAdd ? '+' : (isDeduct ? '-' : '=')}${adjustment.quantity.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
              Text('${adjustment.date.hour.toString().padLeft(2, '0')}:${adjustment.date.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(fontSize: 10, color: t.mutedForeground)),
            ],
          ),
        ],
      ),
    );
  }
}
