import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cost_engine.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/badge_chip.dart';
import '../../../core/widgets/item_row.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../data/models/cost_breakdown.dart';
import '../../../data/models/ingredient.dart';
import '../../../data/models/menu_item.dart';
import '../../../data/models/unit.dart';
import '../../kitchen/bloc/kitchen_bloc.dart';
import '../widgets/insight_card.dart';
import '../widgets/metric_card.dart';

class _MenuCost {
  final MenuItem item;
  final double cost;
  final double wastageLoss;
  final double profit;
  final double margin;
  final List<ComponentCost> componentCosts;
  _MenuCost(this.item, this.cost, this.wastageLoss, this.profit, this.margin, this.componentCosts);
}

/// Direct port of Dashboard.tsx — same derivations, laid out as a single
/// scrollable column instead of a 3-column CSS grid (mobile-first, not a
/// shrunk desktop grid).
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: BlocBuilder<KitchenBloc, KitchenState>(
        builder: (context, state) {
          if (state.loading) return const Center(child: CircularProgressIndicator());

          final menuCosts = state.menuItems.map((item) {
            final cost = getMenuItemCost(item, state.ingredients, state.recipes);
            final profit = item.sellingPrice - cost.totalCost;
            final margin = item.sellingPrice > 0 ? (profit / item.sellingPrice) * 100 : 0.0;
            return _MenuCost(item, cost.totalCost, cost.wastageLoss, profit, margin, cost.componentCosts);
          }).toList();

          final totalRevenue = menuCosts.fold<double>(0, (s, m) => s + m.item.sellingPrice);
          final totalCost = menuCosts.fold<double>(0, (s, m) => s + m.cost);
          final totalProfit = totalRevenue - totalCost;
          final avgMargin = menuCosts.isEmpty ? 0.0 : menuCosts.fold<double>(0, (s, m) => s + m.margin) / menuCosts.length;
          final totalWastage = menuCosts.fold<double>(0, (s, m) => s + m.wastageLoss);
          final lowStockItems = state.ingredients.where((i) => i.stock <= i.lowStockThreshold).toList();

          _MenuCost? topCostItem;
          for (final m in menuCosts) {
            if (topCostItem == null || m.cost > topCostItem.cost) topCostItem = m;
          }

          final allComponentCosts = menuCosts.expand((m) => m.componentCosts).toList();
          ComponentCost? topCostDriver;
          for (final c in allComponentCosts) {
            if (topCostDriver == null || c.cost > topCostDriver.cost) topCostDriver = c;
          }

          final highWastageIngredients = state.ingredients
              .map((i) => (
                    ingredient: i,
                    wastePct: ((i.purchaseQuantity - i.usableQuantity) / i.purchaseQuantity) * 100,
                  ))
              .where((r) => r.wastePct > 15)
              .toList()
            ..sort((a, b) => b.wastePct.compareTo(a.wastePct));

          final lowMarginItems = menuCosts.where((m) => m.margin < 30 && m.margin > 0).toList()
            ..sort((a, b) => a.margin.compareTo(b.margin));

          final sortedMenuCosts = [...menuCosts]..sort((a, b) => a.margin.compareTo(b.margin));

          final t = context.tokens;

          return RefreshIndicator(
            onRefresh: () async => context.read<KitchenBloc>().add(const LoadKitchenData()),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + AppShell.bottomContentInset(context)),
              children: [
                Text('Profitability overview', style: TextStyle(color: t.mutedForeground, fontSize: 13)),
                const SizedBox(height: 16),

                MetricCard(
                  label: 'Total Profit',
                  value: formatCurrency(totalProfit),
                  signalText: totalProfit > 0 ? '${formatPercentage(avgMargin)} avg margin' : 'You are losing money',
                  tone: totalProfit > 0 ? MetricTone.positive : MetricTone.negative,
                ),
                const SizedBox(height: 12),
                MetricCard(
                  label: 'Wastage Loss',
                  value: formatCurrency(totalWastage),
                  signalText: totalWastage > totalProfit * 0.15 ? 'Wastage is reducing your margin' : 'Wastage under control',
                  tone: totalWastage > totalProfit * 0.15 ? MetricTone.warning : MetricTone.positive,
                ),
                const SizedBox(height: 12),
                MetricCard(
                  label: 'Low Stock',
                  value: '${lowStockItems.length}',
                  signalText: lowStockItems.isNotEmpty
                      ? '${lowStockItems.take(2).map((i) => i.name).join(', ')} need attention'
                      : 'All levels healthy',
                  tone: lowStockItems.isNotEmpty ? MetricTone.negative : MetricTone.positive,
                ),

                if (lowMarginItems.isNotEmpty || highWastageIngredients.isNotEmpty || topCostDriver != null) ...[
                  const SizedBox(height: 20),
                  if (lowMarginItems.isNotEmpty)
                    InsightCard(
                      icon: Icons.trending_down,
                      iconColor: t.loss,
                      title: 'Low Profit Items',
                      items: lowMarginItems
                          .take(3)
                          .map((m) => InsightItem(label: m.item.name, value: formatPercentage(m.margin), tone: BadgeTone.danger))
                          .toList(),
                    ),
                  if (highWastageIngredients.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    InsightCard(
                      icon: Icons.trending_up,
                      iconColor: t.warning,
                      title: 'High Wastage',
                      detail: 'Reducing margin',
                      items: highWastageIngredients
                          .take(3)
                          .map((r) => InsightItem(label: r.ingredient.name, value: formatPercentage(r.wastePct), tone: BadgeTone.warning))
                          .toList(),
                    ),
                  ],
                  if (topCostDriver != null) ...[
                    const SizedBox(height: 12),
                    StatCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(Icons.adjust, size: 16, color: t.mutedForeground),
                            const SizedBox(width: 8),
                            Text('TOP COST DRIVER',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
                          ]),
                          const SizedBox(height: 10),
                          Text(formatCurrency(topCostDriver.cost), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(topCostDriver.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text('Highest single component cost across menu',
                              style: TextStyle(fontSize: 11, color: t.mutedForeground)),
                        ],
                      ),
                    ),
                  ],
                ],

                const SizedBox(height: 20),
                StatCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('MENU PERFORMANCE',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
                          Text('${menuCosts.length} items', style: TextStyle(fontSize: 10, color: t.mutedForeground)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (sortedMenuCosts.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Center(child: Text('No menu items yet', style: TextStyle(color: t.mutedForeground, fontSize: 13))),
                        )
                      else
                        for (final m in sortedMenuCosts)
                          ItemRow(
                            dotColor: m.margin < 30 ? t.loss : (m.margin >= 50 ? t.profit : t.warning),
                            title: Text(m.item.name, overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                              '${formatCurrency(m.cost)} cost',
                              style: TextStyle(fontSize: 11, color: t.mutedForeground),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(formatCurrency(m.profit),
                                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: m.profit >= 0 ? t.profit : t.loss)),
                                    Text(formatPercentage(m.margin), style: TextStyle(fontSize: 11, color: t.mutedForeground)),
                                  ],
                                ),
                                if (m.margin < 30) ...[
                                  const SizedBox(width: 6),
                                  const BadgeChip(label: 'Low', tone: BadgeTone.danger),
                                ],
                              ],
                            ),
                          ),
                    ],
                  ),
                ),

                if (topCostItem != null) ...[
                  const SizedBox(height: 12),
                  StatCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.arrow_outward, size: 16, color: t.mutedForeground),
                          const SizedBox(width: 8),
                          Text('MOST EXPENSIVE ITEM',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
                        ]),
                        const SizedBox(height: 10),
                        Text(formatCurrency(topCostItem.cost), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(topCostItem.item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],

                if (lowStockItems.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  StatCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.warning_amber_rounded, size: 16, color: t.warning),
                          const SizedBox(width: 8),
                          Text('LOW STOCK',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
                        ]),
                        const SizedBox(height: 6),
                        for (final Ingredient i in lowStockItems)
                          ItemRow(
                            dotColor: t.loss,
                            title: Text(i.name, overflow: TextOverflow.ellipsis),
                            trailing: BadgeChip(label: '${i.stock} ${i.unit.value}', tone: BadgeTone.danger),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
