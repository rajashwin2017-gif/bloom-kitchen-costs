import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cost_engine.dart';
import '../../../core/utils/csv_exporter.dart';
import '../../../core/utils/csv_importer.dart';
import '../../../core/di/injector.dart';
import '../../../services/notification_service.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/badge_chip.dart';
import '../../../core/widgets/import_progress_bar.dart';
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
        bottom: ImportProgressBar.maybe(context),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'export') _export(context);
              if (value == 'import') _import(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'export', child: ListTile(leading: Icon(Icons.ios_share), title: Text('Export CSV'))),
              PopupMenuItem(value: 'import', child: ListTile(leading: Icon(Icons.file_download_outlined), title: Text('Import CSV'))),
            ],
          ),
        ],
      ),
      floatingActionButtonLocation: AppShell.fabLocation(context),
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
              padding: EdgeInsets.fromLTRB(16, 8, 16, 90 + AppShell.bottomContentInset(context)),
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
    final messenger = ScaffoldMessenger.of(context);
    final mqSize = MediaQuery.of(context).size;
    final shareOrigin = Rect.fromLTWH(0, 0, mqSize.width, mqSize.height / 2);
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
    final outcome = await exportToCSV(rows, 'menu-items', sharePositionOrigin: shareOrigin);
    switch (outcome) {
      case ExportOutcome.noData:
        messenger.showSnackBar(const SnackBar(content: Text('Nothing to export yet.')));
      case ExportOutcome.dismissed:
        break; // user backed out of the share sheet — no confirmation
      case ExportOutcome.completed:
        messenger.showSnackBar(const SnackBar(content: Text('Menu items exported to CSV.')));
        await getIt<NotificationService>().notifyExport('menu item', rowCount: state.menuItems.length);
    }
  }

  Future<void> _import(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final bloc = context.read<KitchenBloc>();
    final state = bloc.state;

    final List<Map<String, String>>? rows;
    try {
      rows = await pickCsvRows();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e is FormatException ? e.message : 'Could not read file: $e')));
      return;
    }
    if (rows == null) return;

    String pick(Map<String, String> r, List<String> keys) {
      for (final k in keys) {
        final v = r[k];
        if (v != null && v.isNotEmpty) return v;
      }
      return '';
    }

    String? resolveId(String type, String name) {
      final lower = name.toLowerCase();
      if (type.toLowerCase() == 'recipe') {
        return state.recipes.where((x) => x.name.toLowerCase() == lower).map((x) => x.id).firstOrNull;
      }
      return state.ingredients.where((x) => x.name.toLowerCase() == lower).map((x) => x.id).firstOrNull;
    }

    final groups = <String, List<Map<String, String>>>{};
    for (final r in rows) {
      final name = pick(r, ['Menu Item Name', 'Name', 'menu_item_name']);
      if (name.isEmpty) continue;
      groups.putIfAbsent(name, () => []).add(r);
    }

    var unresolved = 0;
    final parsed = <MenuItem>[];
    for (final entry in groups.entries) {
      final first = entry.value.first;
      final components = <RecipeComponent>[];
      for (final r in entry.value) {
        final compName = pick(r, ['Component Name', 'component_name']);
        if (compName.isEmpty) continue;
        final compType = pick(r, ['Component Type', 'component_type']);
        final id = resolveId(compType, compName);
        if (id == null) {
          unresolved++;
          continue;
        }
        final unitStr = pick(r, ['Component Unit', 'component_unit']);
        components.add(RecipeComponent(
          type: compType.toLowerCase() == 'recipe' ? ComponentType.recipe : ComponentType.ingredient,
          id: id,
          quantity: parseCsvNum(pick(r, ['Component Quantity', 'component_quantity'])) ?? 0,
          usageUnit: unitStr.isEmpty ? null : UnitJson.fromString(unitStr.toLowerCase()),
        ));
      }
      parsed.add(MenuItem(
        id: '',
        name: entry.key,
        components: components,
        sellingPrice: parseCsvNum(pick(first, ['Selling Price', 'selling_price', 'Price'])) ?? 0,
        category: pick(first, ['Category', 'category']),
      ));
    }

    if (parsed.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('No valid rows found. Need a "Menu Item Name" column.')));
      return;
    }
    if (unresolved > 0) {
      messenger.showSnackBar(SnackBar(
        content: Text('$unresolved component row(s) skipped — name not found in ingredients/recipes.'),
      ));
    }
    bloc.add(ImportMenuItemsRequested(parsed));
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
