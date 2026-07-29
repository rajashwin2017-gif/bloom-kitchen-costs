import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cost_engine.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/badge_chip.dart';
import '../../../core/widgets/component_picker.dart';
import '../../../core/widgets/component_row.dart';
import '../../../data/models/menu_item.dart';
import '../../../data/models/recipe_component.dart';
import '../../../data/models/unit.dart';
import '../../kitchen/bloc/kitchen_bloc.dart';
import '../cubit/menu_item_form_cubit.dart';

class MenuItemFormPage extends StatelessWidget {
  final String? menuItemId;
  const MenuItemFormPage({super.key, this.menuItemId});

  @override
  Widget build(BuildContext context) {
    final kitchenState = context.read<KitchenBloc>().state;
    MenuItem? editing;
    if (menuItemId != null) {
      for (final m in kitchenState.menuItems) {
        if (m.id == menuItemId) editing = m;
      }
    }

    return BlocProvider(
      create: (_) {
        final cubit = MenuItemFormCubit();
        if (editing != null) cubit.loadMenuItem(editing);
        return cubit;
      },
      child: _MenuItemFormView(editing: editing),
    );
  }
}

class _MenuItemFormView extends StatefulWidget {
  final MenuItem? editing;
  const _MenuItemFormView({this.editing});

  @override
  State<_MenuItemFormView> createState() => _MenuItemFormViewState();
}

class _MenuItemFormViewState extends State<_MenuItemFormView> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _category;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _name = TextEditingController(text: e?.name ?? '');
    _price = TextEditingController(text: e != null ? _fmt(e.sellingPrice) : '');
    _category = TextEditingController(text: e?.category ?? '');
  }

  String _fmt(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _category.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final kitchenState = context.watch<KitchenBloc>().state;
    final cubit = context.read<MenuItemFormCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(widget.editing != null ? 'Edit Menu Item' : 'New Menu Item')),
      body: BlocBuilder<MenuItemFormCubit, MenuItemFormState>(
        builder: (context, form) {
          final tempItem = MenuItem(
            id: '__temp__',
            name: form.name,
            components: form.components,
            sellingPrice: form.sellingPrice,
            category: form.category,
          );
          final liveCost = getMenuItemCost(tempItem, kitchenState.ingredients, kitchenState.recipes);
          final liveProfit = form.sellingPrice - liveCost.totalCost;
          final liveMargin = form.sellingPrice > 0 ? (liveProfit / form.sellingPrice) * 100 : 0.0;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              AppTextField(label: 'Name', controller: _name, onChanged: cubit.setName),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: AppTextField(
                    label: 'Selling Price',
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (v) => cubit.setSellingPrice(double.tryParse(v) ?? 0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: 'Category',
                    controller: _category,
                    hint: 'e.g. Burgers',
                    onChanged: cubit.setCategory,
                  ),
                ),
              ]),
              const SizedBox(height: 20),
              ComponentPicker(
                ingredients: kitchenState.ingredients,
                recipes: kitchenState.recipes,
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: t.card, border: Border.all(color: t.border), borderRadius: BorderRadius.circular(kRadius + 4)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FINANCIALS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
                    const SizedBox(height: 14),
                    Center(
                      child: Column(
                        children: [
                          Text('Profit', style: TextStyle(fontSize: 11, color: t.mutedForeground)),
                          const SizedBox(height: 2),
                          Text(formatCurrency(liveProfit),
                              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: liveProfit >= 0 ? t.profit : t.loss)),
                          const SizedBox(height: 8),
                          BadgeChip(
                            label: '${formatPercentage(liveMargin)} margin',
                            tone: liveMargin >= 50 ? BadgeTone.success : (liveMargin >= 30 ? BadgeTone.warning : BadgeTone.danger),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('Cost', style: TextStyle(color: t.mutedForeground, fontSize: 13)),
                      Text(formatCurrency(liveCost.totalCost), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    ]),
                    const SizedBox(height: 6),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('Selling Price', style: TextStyle(color: t.mutedForeground, fontSize: 13)),
                      Text(formatCurrency(form.sellingPrice), style: const TextStyle(fontSize: 13)),
                    ]),
                    if (liveCost.componentCosts.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          childrenPadding: EdgeInsets.zero,
                          title: Text('View cost breakdown', style: TextStyle(fontSize: 12, color: t.mutedForeground)),
                          children: [
                            for (final c in liveCost.componentCosts)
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
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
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

  void _submit(BuildContext context, MenuItemFormCubit cubit) {
    if (cubit.state.name.trim().isEmpty) return;
    final bloc = context.read<KitchenBloc>();
    final draft = cubit.toMenuItem(id: widget.editing?.id ?? '');
    if (widget.editing != null) {
      bloc.add(UpdateMenuItemRequested(widget.editing!.id, draft.toInsertJson()));
    } else {
      bloc.add(AddMenuItemRequested(draft));
    }
    Navigator.of(context).pop();
  }
}
