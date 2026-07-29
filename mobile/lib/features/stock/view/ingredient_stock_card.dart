import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cost_engine.dart';
import '../../../core/utils/stock_helpers.dart';
import '../../../core/widgets/badge_chip.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../data/models/ingredient.dart';
import '../../../data/models/stock_adjustment.dart';
import '../../../data/models/unit.dart';
import '../../kitchen/bloc/kitchen_bloc.dart';
import '../cubit/stock_ui_cubit.dart';

/// Mirrors the ingredient card in StockPage.tsx: level badge, stock bar,
/// quick +/-1/+/-5 buttons, and a "More" panel with add/deduct/manual +
/// reason for a precise adjustment.
class IngredientStockCard extends StatelessWidget {
  final Ingredient ingredient;
  const IngredientStockCard({super.key, required this.ingredient});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final level = getAlertLevel(ingredient.stock, ingredient.lowStockThreshold);
    final color = getAlertColor(level, t);
    final pct = getStockPercentage(ingredient.stock, ingredient.lowStockThreshold);
    final costs = getIngredientCost(ingredient);

    return BlocBuilder<StockUiCubit, StockUiState>(
      buildWhen: (p, c) => p.adjustingId != c.adjustingId || p.adjustType != c.adjustType,
      builder: (context, ui) {
        final isAdjusting = ui.adjustingId == ingredient.id;
        return StatCard(
          ringColor: level == AlertLevel.critical ? t.loss.withValues(alpha: 0.25) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ingredient.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                        Text('${formatCurrency(costs.costPerUsableUnit)}/${ingredient.unit.value}', style: TextStyle(fontSize: 11, color: t.mutedForeground)),
                      ],
                    ),
                  ),
                  BadgeChip(
                    label: switch (level) {
                      AlertLevel.critical => 'Critical',
                      AlertLevel.warning => 'Warning',
                      AlertLevel.healthy => 'Healthy',
                    },
                    tone: switch (level) {
                      AlertLevel.critical => BadgeTone.danger,
                      AlertLevel.warning => BadgeTone.warning,
                      AlertLevel.healthy => BadgeTone.success,
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    ingredient.stock == ingredient.stock.roundToDouble() ? ingredient.stock.toInt().toString() : ingredient.stock.toStringAsFixed(2),
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: level != AlertLevel.healthy ? color : null),
                  ),
                  const SizedBox(width: 4),
                  Text(ingredient.unit.value, style: TextStyle(fontSize: 13, color: t.mutedForeground)),
                  if (ingredient.lowStockThreshold > 0) ...[
                    const SizedBox(width: 8),
                    Text('min: ${ingredient.lowStockThreshold}', style: TextStyle(fontSize: 10, color: t.mutedForeground)),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(value: pct / 100, minHeight: 5, backgroundColor: t.muted, color: color),
              ),
              const SizedBox(height: 10),
              if (!isAdjusting)
                Row(
                  children: [
                    for (final delta in [-5, -1, 1, 5]) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.read<KitchenBloc>().add(AdjustStockRequested(
                                ingredientId: ingredient.id,
                                quantity: delta.abs().toDouble(),
                                type: delta > 0 ? StockAdjustmentType.add : StockAdjustmentType.deduct,
                                reason: 'Quick ${delta > 0 ? 'add' : 'deduct'}',
                              )),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            foregroundColor: delta > 0 ? t.profit : t.loss,
                          ),
                          child: Text(delta > 0 ? '+$delta' : '$delta', style: const TextStyle(fontSize: 12)),
                        ),
                      ),
                      if (delta != 5) const SizedBox(width: 4),
                    ],
                    const SizedBox(width: 4),
                    OutlinedButton(
                      onPressed: () => context.read<StockUiCubit>().startAdjusting(ingredient.id),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                      child: const Text('More', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                )
              else
                _AdjustPanel(ingredient: ingredient),
            ],
          ),
        );
      },
    );
  }
}

class _AdjustPanel extends StatefulWidget {
  final Ingredient ingredient;
  const _AdjustPanel({required this.ingredient});

  @override
  State<_AdjustPanel> createState() => _AdjustPanelState();
}

class _AdjustPanelState extends State<_AdjustPanel> {
  final _qtyController = TextEditingController();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _qtyController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ui = context.watch<StockUiCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final type in StockAdjustmentType.values) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.read<StockUiCubit>().setAdjustType(type),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    backgroundColor: ui.adjustType == type ? t.primary : null,
                    foregroundColor: ui.adjustType == type ? t.primaryForeground : t.foreground,
                  ),
                  icon: Icon(
                    switch (type) {
                      StockAdjustmentType.add => Icons.add,
                      StockAdjustmentType.deduct => Icons.remove,
                      StockAdjustmentType.manual => Icons.restart_alt,
                    },
                    size: 14,
                  ),
                  label: Text(type.value[0].toUpperCase() + type.value.substring(1), style: const TextStyle(fontSize: 11)),
                ),
              ),
              if (type != StockAdjustmentType.manual) const SizedBox(width: 4),
            ],
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _qtyController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(
            isDense: true,
            hintText: ui.adjustType == StockAdjustmentType.manual ? 'Set to…' : 'Quantity…',
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _reasonController,
          decoration: const InputDecoration(isDense: true, hintText: 'Reason (optional)'),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.read<StockUiCubit>().cancelAdjusting(),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  final qty = double.tryParse(_qtyController.text);
                  if (qty == null) return;
                  context.read<KitchenBloc>().add(AdjustStockRequested(
                        ingredientId: widget.ingredient.id,
                        quantity: qty,
                        type: ui.adjustType,
                        reason: _reasonController.text.trim().isEmpty ? '${ui.adjustType.value} stock' : _reasonController.text.trim(),
                      ));
                  context.read<StockUiCubit>().cancelAdjusting();
                },
                child: const Text('Apply'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
