import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cost_engine.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/ingredient.dart';
import '../../../data/models/unit.dart';
import '../../kitchen/bloc/kitchen_bloc.dart';

Future<void> showIngredientFormSheet(BuildContext context, {Ingredient? editing}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: context.read<KitchenBloc>(),
      child: _IngredientFormSheet(editing: editing),
    ),
  );
}

class _IngredientFormSheet extends StatefulWidget {
  final Ingredient? editing;
  const _IngredientFormSheet({this.editing});

  @override
  State<_IngredientFormSheet> createState() => _IngredientFormSheetState();
}

class _IngredientFormSheetState extends State<_IngredientFormSheet> {
  late final TextEditingController _name;
  late final TextEditingController _purchaseQty;
  late final TextEditingController _purchasePrice;
  late final TextEditingController _usableQty;
  late final TextEditingController _stock;
  late final TextEditingController _lowStockThreshold;
  late Unit _unit;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _name = TextEditingController(text: e?.name ?? '');
    _purchaseQty = TextEditingController(text: e != null ? _fmt(e.purchaseQuantity) : '');
    _purchasePrice = TextEditingController(text: e != null ? _fmt(e.purchasePrice) : '');
    _usableQty = TextEditingController(text: e != null ? _fmt(e.usableQuantity) : '');
    _stock = TextEditingController(text: e != null ? _fmt(e.stock) : '');
    _lowStockThreshold = TextEditingController(text: e != null ? _fmt(e.lowStockThreshold) : '');
    _unit = e?.unit ?? Unit.kg;
    for (final c in [_name, _purchaseQty, _purchasePrice, _usableQty, _stock, _lowStockThreshold]) {
      c.addListener(() => setState(() {}));
    }
  }

  String _fmt(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    for (final c in [_name, _purchaseQty, _purchasePrice, _usableQty, _stock, _lowStockThreshold]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) => double.tryParse(c.text) ?? 0;

  void _submit() {
    if (_name.text.trim().isEmpty) return;
    final draft = Ingredient(
      id: widget.editing?.id ?? '',
      name: _name.text.trim(),
      unit: _unit,
      purchaseQuantity: _num(_purchaseQty),
      purchasePrice: _num(_purchasePrice),
      usableQuantity: _num(_usableQty),
      stock: _num(_stock),
      lowStockThreshold: _num(_lowStockThreshold),
    );
    final bloc = context.read<KitchenBloc>();
    if (widget.editing != null) {
      bloc.add(UpdateIngredientRequested(widget.editing!.id, draft.toInsertJson()));
    } else {
      bloc.add(AddIngredientRequested(draft));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final purchaseQty = _num(_purchaseQty);
    final usableQty = _num(_usableQty);
    final purchasePrice = _num(_purchasePrice);
    final showPreview = purchaseQty > 0 && usableQty > 0;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: t.background,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(kRadius + 8)),
          ),
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(widget.editing != null ? 'Edit Ingredient' : 'New Ingredient',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
                ],
              ),
              const SizedBox(height: 8),
              AppTextField(label: 'Name', controller: _name, hint: 'e.g. Onion'),
              const SizedBox(height: 14),
              Text('UNIT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
              const SizedBox(height: 6),
              SegmentedButton<Unit>(
                segments: Unit.values.map((u) => ButtonSegment(value: u, label: Text(u.value))).toList(),
                selected: {_unit},
                onSelectionChanged: (s) => setState(() => _unit = s.first),
                showSelectedIcon: false,
              ),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: AppTextField(label: 'Purchase Qty', controller: _purchaseQty, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 12),
                Expanded(child: AppTextField(label: 'Purchase Price', controller: _purchasePrice, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: AppTextField(label: 'Usable Qty', controller: _usableQty, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 12),
                Expanded(child: AppTextField(label: 'Stock', controller: _stock, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
              ]),
              const SizedBox(height: 14),
              AppTextField(label: 'Low Stock Alert', controller: _lowStockThreshold, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
              if (showPreview) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: t.border)),
                  ),
                  child: Row(
                    children: [
                      Text('Cost per usable ${_unit.value}', style: TextStyle(fontSize: 11, color: t.mutedForeground)),
                      const Spacer(),
                      Text(
                        formatCurrency(purchasePrice / (usableQty == 0 ? 1 : usableQty)),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              AppButton(label: widget.editing != null ? 'Update' : 'Save', icon: Icons.check, expand: true, onPressed: _submit),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
