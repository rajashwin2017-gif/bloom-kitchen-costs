import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
import '../../../data/models/unit.dart';
import '../../kitchen/bloc/kitchen_bloc.dart';
import '../cubit/ingredients_ui_cubit.dart';
import 'ingredient_form_sheet.dart';

class IngredientsPage extends StatelessWidget {
  const IngredientsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => IngredientsUiCubit(),
      child: const _IngredientsView(),
    );
  }
}

class _IngredientsView extends StatelessWidget {
  const _IngredientsView();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingredients'),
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
        heroTag: 'ingredients_fab',
        onPressed: () => showIngredientFormSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: BlocBuilder<KitchenBloc, KitchenState>(
        builder: (context, state) {
          if (state.loading) return const Center(child: CircularProgressIndicator());

          final sorted = [...state.ingredients]..sort((a, b) {
              final aLow = a.stock <= a.lowStockThreshold ? 1 : 0;
              final bLow = b.stock <= b.lowStockThreshold ? 1 : 0;
              if (aLow != bLow) return bLow - aLow;
              final aWaste = ((a.purchaseQuantity - a.usableQuantity) / a.purchaseQuantity) * 100;
              final bWaste = ((b.purchaseQuantity - b.usableQuantity) / b.purchaseQuantity) * 100;
              return bWaste.compareTo(aWaste);
            });

          return RefreshIndicator(
            onRefresh: () async => context.read<KitchenBloc>().add(const LoadKitchenData()),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 90 + AppShell.bottomContentInset(context)),
              children: [
                Text('${state.ingredients.length} tracked', style: TextStyle(color: t.mutedForeground, fontSize: 12)),
                const SizedBox(height: 12),
                if (sorted.isEmpty) const EmptyState(message: 'No ingredients yet. Tap Add to create one.'),
                for (final ing in sorted) ...[
                  _IngredientCard(ingredient: ing),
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
    final rows = state.ingredients.map((i) {
      final c = getIngredientCost(i);
      return {
        'Name': i.name,
        'Unit': i.unit.value,
        'PurchaseQty': i.purchaseQuantity,
        'PurchasePrice': i.purchasePrice,
        'UsableQty': i.usableQuantity,
        'WastagePercent': c.wastagePercentage.toStringAsFixed(1),
        'CostPerUsableUnit': c.costPerUsableUnit.toStringAsFixed(3),
        'Stock': i.stock,
      };
    }).toList();
    final outcome = await exportToCSV(rows, 'ingredients', sharePositionOrigin: shareOrigin);
    switch (outcome) {
      case ExportOutcome.noData:
        messenger.showSnackBar(const SnackBar(content: Text('Nothing to export yet.')));
      case ExportOutcome.dismissed:
        break; // user backed out of the share sheet — no confirmation
      case ExportOutcome.completed:
        messenger.showSnackBar(const SnackBar(content: Text('Ingredients exported to CSV.')));
        await getIt<NotificationService>().notifyExport('ingredient', rowCount: rows.length);
    }
  }

  Future<void> _import(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final bloc = context.read<KitchenBloc>();
    final List<Map<String, String>>? rows;
    try {
      rows = await pickCsvRows();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e is FormatException ? e.message : 'Could not read file: $e')));
      return;
    }
    if (rows == null) return; // cancelled

    String pick(Map<String, String> r, List<String> keys) {
      for (final k in keys) {
        final v = r[k];
        if (v != null && v.isNotEmpty) return v;
      }
      return '';
    }

    final parsed = <Ingredient>[];
    for (final r in rows) {
      final name = pick(r, ['Name', 'name', 'Ingredient']);
      if (name.isEmpty) continue;
      parsed.add(Ingredient(
        id: '',
        name: name,
        unit: UnitJson.fromString(pick(r, ['Unit', 'unit']).toLowerCase()),
        purchaseQuantity: parseCsvNum(pick(r, ['PurchaseQty', 'Purchase Quantity', 'purchase_quantity'])) ?? 0,
        purchasePrice: parseCsvNum(pick(r, ['PurchasePrice', 'Purchase Price', 'purchase_price'])) ?? 0,
        usableQuantity: parseCsvNum(pick(r, ['UsableQty', 'Usable Quantity', 'usable_quantity'])) ?? 0,
        stock: parseCsvNum(pick(r, ['Stock', 'stock'])) ?? 0,
        lowStockThreshold: parseCsvNum(pick(r, ['LowStockThreshold', 'Low Stock Threshold', 'low_stock_threshold'])) ?? 0,
      ));
    }

    if (parsed.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('No valid rows found. Need at least a "Name" column.')));
      return;
    }
    bloc.add(ImportIngredientsRequested(parsed));
  }
}

class _IngredientCard extends StatelessWidget {
  final Ingredient ingredient;
  const _IngredientCard({required this.ingredient});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final cost = getIngredientCost(ingredient);
    final lowStock = ingredient.stock <= ingredient.lowStockThreshold;

    return BlocBuilder<IngredientsUiCubit, String?>(
      builder: (context, expandedId) {
        final expanded = expandedId == ingredient.id;
        return StatCard(
          ringColor: lowStock ? t.loss.withValues(alpha: 0.3) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => context.read<IngredientsUiCubit>().toggle(ingredient.id),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(child: Text(ingredient.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                          if (lowStock) ...[const SizedBox(width: 8), const BadgeChip(label: 'Low stock', tone: BadgeTone.danger)],
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(formatCurrency(cost.costPerUsableUnit), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        Text('per ${ingredient.unit.value}', style: TextStyle(fontSize: 10, color: t.mutedForeground)),
                      ],
                    ),
                    Icon(expanded ? Icons.expand_less : Icons.expand_more, color: t.mutedForeground),
                  ],
                ),
              ),
              if (expanded) ...[
                Divider(height: 24, color: t.border),
                Row(
                  children: [
                    _stat(t, 'Purchase Qty', '${ingredient.purchaseQuantity} ${ingredient.unit.value}'),
                    _stat(t, 'Usable Qty', '${ingredient.usableQuantity} ${ingredient.unit.value}'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _stat(t, 'Wastage', formatPercentage(cost.wastagePercentage), warn: cost.wastagePercentage > 15),
                    _stat(t, 'Stock', '${ingredient.stock} ${ingredient.unit.value}', warn: lowStock),
                  ],
                ),
                if (cost.wastagePercentage > 15) ...[
                  const SizedBox(height: 10),
                  Text(
                    '⚠ ${formatPercentage(cost.wastagePercentage)} wastage — adds ${formatCurrency(cost.wastageLoss)} per purchase',
                    style: TextStyle(fontSize: 11, color: t.warning),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => showIngredientFormSheet(context, editing: ingredient),
                      icon: const Icon(Icons.edit_outlined, size: 15),
                      label: const Text('Edit'),
                    ),
                    TextButton.icon(
                      onPressed: () => _confirmDelete(context, ingredient),
                      icon: Icon(Icons.delete_outline, size: 15, color: t.destructive),
                      label: Text('Delete', style: TextStyle(color: t.destructive)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _stat(ColorTokens t, String label, String value, {bool warn = false}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: t.mutedForeground)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: warn ? t.warning : null)),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Ingredient ingredient) {
    final bloc = context.read<KitchenBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete ingredient?'),
        content: Text('This removes "${ingredient.name}" permanently.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              bloc.add(DeleteIngredientRequested(ingredient.id));
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
