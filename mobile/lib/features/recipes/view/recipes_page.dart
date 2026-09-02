import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
import '../../../data/models/cost_breakdown.dart';
import '../../../data/models/ingredient.dart';
import '../../../data/models/recipe.dart';
import '../../../data/models/recipe_component.dart';
import '../../../data/models/unit.dart';
import '../../kitchen/bloc/kitchen_bloc.dart';

class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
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
        heroTag: 'recipes_fab',
        onPressed: () => context.push('/recipes/new'),
        icon: const Icon(Icons.add),
        label: const Text('New Recipe'),
      ),
      body: BlocBuilder<KitchenBloc, KitchenState>(
        builder: (context, state) {
          if (state.loading) return const Center(child: CircularProgressIndicator());
          return RefreshIndicator(
            onRefresh: () async => context.read<KitchenBloc>().add(const LoadKitchenData()),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 90 + AppShell.bottomContentInset(context)),
              children: [
                Text('${state.recipes.length} recipes', style: TextStyle(color: context.tokens.mutedForeground, fontSize: 12)),
                const SizedBox(height: 12),
                if (state.recipes.isEmpty) const EmptyState(message: 'No recipes yet. Tap New Recipe to build one.'),
                for (final recipe in state.recipes) ...[
                  _RecipeCard(recipe: recipe, ingredients: state.ingredients, recipes: state.recipes),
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
    for (final r in state.recipes) {
      if (r.components.isEmpty) {
        rows.add({
          'Recipe Name': r.name,
          'Yield Quantity': r.yieldQuantity,
          'Yield Unit': r.yieldUnit.value,
          'Component Type': '',
          'Component Name': '',
          'Component Quantity': '',
          'Component Unit': '',
        });
        continue;
      }
      for (final comp in r.components) {
        rows.add({
          'Recipe Name': r.name,
          'Yield Quantity': r.yieldQuantity,
          'Yield Unit': r.yieldUnit.value,
          'Component Type': comp.type.value,
          'Component Name': componentName(comp),
          'Component Quantity': comp.quantity,
          'Component Unit': comp.usageUnit?.value ?? '',
        });
      }
    }
    final outcome = await exportToCSV(rows, 'recipes', sharePositionOrigin: shareOrigin);
    switch (outcome) {
      case ExportOutcome.noData:
        messenger.showSnackBar(const SnackBar(content: Text('Nothing to export yet.')));
      case ExportOutcome.dismissed:
        break; // user backed out of the share sheet — no confirmation
      case ExportOutcome.completed:
        messenger.showSnackBar(const SnackBar(content: Text('Recipes exported to CSV.')));
        await getIt<NotificationService>().notifyExport('recipe', rowCount: state.recipes.length);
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

    // Group rows by recipe name, preserving order.
    final groups = <String, List<Map<String, String>>>{};
    for (final r in rows) {
      final name = pick(r, ['Recipe Name', 'Name', 'recipe_name']);
      if (name.isEmpty) continue;
      groups.putIfAbsent(name, () => []).add(r);
    }

    var unresolved = 0;
    final parsed = <Recipe>[];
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
      parsed.add(Recipe(
        id: '',
        name: entry.key,
        components: components,
        yieldQuantity: parseCsvNum(pick(first, ['Yield Quantity', 'yield_quantity'])) ?? 1,
        yieldUnit: UnitJson.fromString(pick(first, ['Yield Unit', 'yield_unit']).toLowerCase()),
      ));
    }

    if (parsed.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('No valid rows found. Need a "Recipe Name" column.')));
      return;
    }
    if (unresolved > 0) {
      messenger.showSnackBar(SnackBar(
        content: Text('$unresolved component row(s) skipped — name not found in ingredients/recipes.'),
      ));
    }
    bloc.add(ImportRecipesRequested(parsed));
  }
}

class _RecipeCard extends StatefulWidget {
  final Recipe recipe;
  final List<Ingredient> ingredients;
  final List<Recipe> recipes;
  const _RecipeCard({required this.recipe, required this.ingredients, required this.recipes});

  @override
  State<_RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<_RecipeCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final CostBreakdown cost = getRecipeCost(
      widget.recipe,
      widget.ingredients,
      widget.recipes,
    );
    final perUnitLooksLow = cost.totalCost > 0 && (cost.totalCost / widget.recipe.yieldQuantity) < 0.01;

    return StatCard(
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
                    Row(children: [
                      Flexible(child: Text(widget.recipe.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                      if (perUnitLooksLow) ...[const SizedBox(width: 6), const BadgeChip(label: 'Check yield', tone: BadgeTone.warning)],
                    ]),
                    const SizedBox(height: 2),
                    Text('${widget.recipe.components.length} components · ${widget.recipe.yieldQuantity} ${widget.recipe.yieldUnit.value}',
                        style: TextStyle(fontSize: 11, color: t.mutedForeground)),
                  ],
                ),
              ),
              Text(formatCurrency(cost.totalCost), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: t.mutedForeground),
            ],
          ),
          if (_expanded) ...[
            Divider(height: 24, color: t.border),
            for (final c in cost.componentCosts)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text('${c.name} — ${c.quantity} ${c.unit}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
                    Text(formatCurrency(c.cost), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (cost.wastageLoss > 0)
                  Text('Wastage: ${formatCurrency(cost.wastageLoss)}', style: TextStyle(fontSize: 11, color: t.warning))
                else
                  const SizedBox.shrink(),
                Text('Per unit: ${formatCurrency(cost.totalCost / widget.recipe.yieldQuantity)}/${widget.recipe.yieldUnit.value}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => context.push('/recipes/${widget.recipe.id}/edit'), child: const Text('Edit')),
                TextButton(
                  onPressed: () => _confirmDelete(context, widget.recipe),
                  child: Text('Delete', style: TextStyle(color: t.destructive)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Recipe recipe) {
    final bloc = context.read<KitchenBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete recipe?'),
        content: Text('This removes "${recipe.name}" permanently.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              bloc.add(DeleteRecipeRequested(recipe.id));
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
