import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cost_engine.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/component_picker.dart';
import '../../../core/widgets/component_row.dart';
import '../../../data/models/cost_breakdown.dart';
import '../../../data/models/recipe.dart';
import '../../../data/models/recipe_component.dart';
import '../../../data/models/unit.dart';
import '../../kitchen/bloc/kitchen_bloc.dart';
import '../cubit/recipe_form_cubit.dart';

class RecipeFormPage extends StatelessWidget {
  final String? recipeId;
  const RecipeFormPage({super.key, this.recipeId});

  @override
  Widget build(BuildContext context) {
    final kitchenState = context.read<KitchenBloc>().state;
    Recipe? editing;
    if (recipeId != null) {
      for (final r in kitchenState.recipes) {
        if (r.id == recipeId) editing = r;
      }
    }

    return BlocProvider(
      create: (_) {
        final cubit = RecipeFormCubit();
        if (editing != null) cubit.loadRecipe(editing);
        return cubit;
      },
      child: _RecipeFormView(editing: editing),
    );
  }
}

class _RecipeFormView extends StatefulWidget {
  final Recipe? editing;
  const _RecipeFormView({this.editing});

  @override
  State<_RecipeFormView> createState() => _RecipeFormViewState();
}

class _RecipeFormViewState extends State<_RecipeFormView> {
  late final TextEditingController _name;
  late final TextEditingController _yieldQty;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _name = TextEditingController(text: e?.name ?? '');
    _yieldQty = TextEditingController(text: e != null ? _fmt(e.yieldQuantity) : '');
  }

  String _fmt(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _name.dispose();
    _yieldQty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final kitchenState = context.watch<KitchenBloc>().state;
    final cubit = context.read<RecipeFormCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(widget.editing != null ? 'Edit Recipe' : 'New Recipe')),
      body: BlocBuilder<RecipeFormCubit, RecipeFormState>(
        builder: (context, form) {
          final tempRecipe = Recipe(
            id: '__temp__',
            name: form.name,
            components: form.components,
            yieldQuantity: form.yieldQuantity == 0 ? 1 : form.yieldQuantity,
            yieldUnit: form.yieldUnit,
          );
          final liveCost = getRecipeCost(tempRecipe, kitchenState.ingredients, kitchenState.recipes);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              AppTextField(label: 'Name', controller: _name, onChanged: cubit.setName),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: AppTextField(
                    label: 'Yield Qty',
                    controller: _yieldQty,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (v) => cubit.setYieldQuantity(double.tryParse(v) ?? 0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('YIELD UNIT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<Unit>(
                        initialValue: form.yieldUnit,
                        items: [for (final u in Unit.values) DropdownMenuItem(value: u, child: Text(u.value))],
                        onChanged: (u) {
                          if (u != null) cubit.setYieldUnit(u);
                        },
                      ),
                    ],
                  ),
                ),
              ]),
              const SizedBox(height: 20),
              ComponentPicker(
                ingredients: kitchenState.ingredients,
                recipes: kitchenState.recipes.where((r) => r.id != widget.editing?.id).toList(),
                onAdd: (type, id, baseUnit) => cubit.addComponent(type, id, baseUnit),
              ),
              const SizedBox(height: 14),
              for (int i = 0; i < form.components.length; i++)
                ComponentRow(
                  name: _componentName(form.components[i], kitchenState),
                  quantity: form.components[i].quantity,
                  baseUnit: _componentBaseUnit(form.components[i], kitchenState),
                  currentUnit: form.components[i].usageUnit ?? _componentBaseUnit(form.components[i], kitchenState),
                  onQuantityChanged: (q) => cubit.updateComponentQuantity(i, q),
                  onUnitChanged: (u) => cubit.updateComponentUnit(i, u),
                  onRemove: () => cubit.removeComponent(i),
                ),
              const SizedBox(height: 20),
              _CostPanel(cost: liveCost, yieldQuantity: form.yieldQuantity, yieldUnit: form.yieldUnit),
              const SizedBox(height: 20),
              AppButton(
                label: widget.editing != null ? 'Update' : 'Save',
                icon: Icons.check,
                expand: true,
                onPressed: () => _submit(context, cubit),
              ),
            ],
          );
        },
      ),
    );
  }

  String _componentName(RecipeComponent comp, KitchenState state) {
    if (comp.type == ComponentType.ingredient) {
      for (final i in state.ingredients) {
        if (i.id == comp.id) return i.name;
      }
    } else {
      for (final r in state.recipes) {
        if (r.id == comp.id) return r.name;
      }
    }
    return 'Unknown';
  }

  Unit _componentBaseUnit(RecipeComponent comp, KitchenState state) {
    if (comp.type == ComponentType.ingredient) {
      for (final i in state.ingredients) {
        if (i.id == comp.id) return i.unit;
      }
    } else {
      for (final r in state.recipes) {
        if (r.id == comp.id) return r.yieldUnit;
      }
    }
    return Unit.kg;
  }

  void _submit(BuildContext context, RecipeFormCubit cubit) {
    if (cubit.state.name.trim().isEmpty) return;
    final bloc = context.read<KitchenBloc>();
    final draft = cubit.toRecipe(id: widget.editing?.id ?? '');
    if (widget.editing != null) {
      bloc.add(UpdateRecipeRequested(widget.editing!.id, draft.toInsertJson()));
    } else {
      bloc.add(AddRecipeRequested(draft));
    }
    Navigator.of(context).pop();
  }
}

class _CostPanel extends StatelessWidget {
  final CostBreakdown cost;
  final double yieldQuantity;
  final Unit yieldUnit;

  const _CostPanel({required this.cost, required this.yieldQuantity, required this.yieldUnit});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: t.card, border: Border.all(color: t.border), borderRadius: BorderRadius.circular(kRadius + 4)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('COST', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
          const SizedBox(height: 14),
          Center(
            child: Column(
              children: [
                Text('Total Recipe Cost', style: TextStyle(fontSize: 11, color: t.mutedForeground)),
                const SizedBox(height: 2),
                Text(formatCurrency(cost.totalCost), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                if (yieldQuantity > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('${formatCurrency(cost.totalCost / yieldQuantity)} per ${yieldUnit.value}',
                        style: TextStyle(fontSize: 12, color: t.mutedForeground)),
                  ),
              ],
            ),
          ),
          if (cost.componentCosts.isNotEmpty) ...[
            const SizedBox(height: 16),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: Text('View cost breakdown', style: TextStyle(fontSize: 12, color: t.mutedForeground)),
                children: [
                  for (final c in cost.componentCosts)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(c.name, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis)),
                          Text(formatCurrency(c.cost), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  if (cost.wastageLoss > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Wastage included', style: TextStyle(fontSize: 11, color: t.mutedForeground)),
                          Text(formatCurrency(cost.wastageLoss), style: TextStyle(fontSize: 11, color: t.warning)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
