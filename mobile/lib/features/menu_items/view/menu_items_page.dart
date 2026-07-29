import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cost_engine.dart';
import '../../../core/utils/csv_exporter.dart';
import '../../../core/widgets/badge_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../data/models/ingredient.dart';
import '../../../data/models/menu_item.dart';
import '../../../data/models/recipe.dart';
import '../../../data/models/recipe_component.dart';
import '../../../data/models/unit.dart';
import '../../kitchen/bloc/kitchen_bloc.dart';

class MenuItemsPage extends StatelessWidget {
  const MenuItemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Items'),
        actions: [
          IconButton(icon: const Icon(Icons.ios_share), tooltip: 'Export CSV', onPressed: () => _export(context)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'menu_items_fab',
        onPressed: () => context.push('/menu-items/new'),
        icon: const Icon(Icons.add),
        label: const Text('New Item'),
      ),
      body: BlocBuilder<KitchenBloc, KitchenState>(
        builder: (context, state) {
          if (state.loading) return const Center(child: CircularProgressIndicator());
          return RefreshIndicator(
            onRefresh: () async => context.read<KitchenBloc>().add(const LoadKitchenData()),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
              children: [
                Text('${state.menuItems.length} items', style: TextStyle(color: context.tokens.mutedForeground, fontSize: 12)),
                const SizedBox(height: 12),
                if (state.menuItems.isEmpty) const EmptyState(message: 'No menu items yet. Tap New Item to build one.'),
                for (final item in state.menuItems) ...[
                  _MenuItemCard(item: item, ingredients: state.ingredients, recipes: state.recipes),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    final state = context.read<KitchenBloc>().state;
    String componentName(RecipeComponent c) {
      if (c.type == ComponentType.ingredient) {
        for (final i in state.ingredients) {
          if (i.id == c.id) return i.name;
        }
      } else {
        for (final r in state.recipes) {
          if (r.id == c.id) return r.name;
        }
      }
      return 'Unknown';
    }

    final rows = <Map<String, dynamic>>[];
    for (final m in state.menuItems) {
      if (m.components.isEmpty) {
        rows.add({
          'Menu Item Name': m.name,
          'Selling Price': m.sellingPrice.toStringAsFixed(2),
          'Component Type': '',
          'Component Name': '',
          'Component Quantity': '',
          'Component Unit': '',
        });
        continue;
      }
      for (final comp in m.components) {
        rows.add({
          'Menu Item Name': m.name,
          'Selling Price': m.sellingPrice.toStringAsFixed(2),
          'Component Type': comp.type == ComponentType.ingredient ? 'Ingredient' : 'Recipe',
          'Component Name': componentName(comp),
          'Component Quantity': comp.quantity,
          'Component Unit': comp.usageUnit?.value ?? '',
        });
      }
    }
    await exportToCSV(rows, 'menu-items');
  }
}

class _MenuItemCard extends StatefulWidget {
  final MenuItem item;
  final List<Ingredient> ingredients;
  final List<Recipe> recipes;
  const _MenuItemCard({required this.item, required this.ingredients, required this.recipes});

  @override
  State<_MenuItemCard> createState() => _MenuItemCardState();
}

class _MenuItemCardState extends State<_MenuItemCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final cost = getMenuItemCost(widget.item, widget.ingredients, widget.recipes);
    final profit = widget.item.sellingPrice - cost.totalCost;
    final margin = widget.item.sellingPrice > 0 ? (profit / widget.item.sellingPrice) * 100 : 0.0;
    final isLowMargin = margin < 30 && margin > 0;

    return StatCard(
      ringColor: isLowMargin ? t.loss.withValues(alpha: 0.3) : null,
      onTap: () => setState(() => _expanded = !_expanded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                    Text(widget.item.category, style: TextStyle(fontSize: 11, color: t.mutedForeground)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatCurrency(profit), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: profit >= 0 ? t.profit : t.loss)),
                  Text('profit · ${formatPercentage(margin)}', style: TextStyle(fontSize: 10, color: t.mutedForeground)),
                ],
              ),
              Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: t.mutedForeground),
            ],
          ),
          if (_expanded) ...[
            Divider(height: 24, color: t.border),
            Row(children: [
              _stat(t, 'Cost', formatCurrency(cost.totalCost)),
              _stat(t, 'Selling Price', formatCurrency(widget.item.sellingPrice)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Margin', style: TextStyle(fontSize: 11, color: t.mutedForeground)),
                    const SizedBox(height: 3),
                    BadgeChip(
                      label: formatPercentage(margin),
                      tone: margin >= 50 ? BadgeTone.success : (margin >= 30 ? BadgeTone.warning : BadgeTone.danger),
                    ),
                  ],
                ),
              ),
            ]),
            if (cost.componentCosts.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final c in cost.componentCosts)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(c.name, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
                      Text(formatCurrency(c.cost), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
            if (isLowMargin) ...[
              const SizedBox(height: 8),
              Text('⚠ Low profit margin', style: TextStyle(fontSize: 10, color: t.loss)),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => context.push('/menu-items/${widget.item.id}/edit'), child: const Text('Edit')),
                TextButton(
                  onPressed: () => _confirmDelete(context, widget.item),
                  child: Text('Delete', style: TextStyle(color: t.destructive)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _stat(ColorTokens t, String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: t.mutedForeground)),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, MenuItem item) {
    final bloc = context.read<KitchenBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete menu item?'),
        content: Text('This removes "${item.name}" permanently.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              bloc.add(DeleteMenuItemRequested(item.id));
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
