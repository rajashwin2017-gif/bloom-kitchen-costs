import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/cost_engine.dart';
import '../../data/models/unit.dart';

/// One editable component line (ingredient/sub-recipe + quantity + unit)
/// inside the Recipe / Menu Item builder forms.
class ComponentRow extends StatelessWidget {
  final String name;
  final double quantity;
  final Unit baseUnit;
  final Unit currentUnit;
  final ValueChanged<double> onQuantityChanged;
  final ValueChanged<Unit> onUnitChanged;
  final VoidCallback onRemove;

  const ComponentRow({
    super.key,
    required this.name,
    required this.quantity,
    required this.baseUnit,
    required this.currentUnit,
    required this.onQuantityChanged,
    required this.onUnitChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final compatibleUnits = getCompatibleUnits(baseUnit);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(border: Border.all(color: t.border), borderRadius: BorderRadius.circular(kRadius)),
      child: Row(
        children: [
          Expanded(child: Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
          SizedBox(
            width: 70,
            child: TextFormField(
              initialValue: quantity == 0 ? '' : (quantity == quantity.roundToDouble() ? quantity.toInt().toString() : quantity.toString()),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.right,
              decoration: const InputDecoration(isDense: true, hintText: 'Qty', contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
              onChanged: (v) => onQuantityChanged(double.tryParse(v) ?? 0),
            ),
          ),
          const SizedBox(width: 8),
          if (compatibleUnits.length > 1)
            DropdownButton<Unit>(
              value: currentUnit,
              underline: const SizedBox.shrink(),
              isDense: true,
              style: TextStyle(fontSize: 12, color: t.foreground),
              items: [for (final u in compatibleUnits) DropdownMenuItem(value: u, child: Text(u.value))],
              onChanged: (u) {
                if (u != null) onUnitChanged(u);
              },
            )
          else
            Text(currentUnit.value, style: TextStyle(fontSize: 12, color: t.mutedForeground)),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            onPressed: onRemove,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
