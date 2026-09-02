import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../theme/app_theme.dart';
import '../../features/kitchen/bloc/kitchen_bloc.dart';

/// `AppBar.bottom` widget shown only while a CSV import is running: a
/// "Importing… N%" label over a thin determinate progress bar.
class ImportProgressBar extends StatelessWidget implements PreferredSizeWidget {
  final double value;

  const ImportProgressBar({super.key, required this.value});

  /// Returns the bar when [KitchenState.importProgress] is set, else `null`.
  /// Call from an `AppBar(bottom: ...)` so the slot only takes space during
  /// an import.
  static PreferredSizeWidget? maybe(BuildContext context) {
    final progress = context.select<KitchenBloc, double?>((b) => b.state.importProgress);
    return progress == null ? null : ImportProgressBar(value: progress);
  }

  @override
  Size get preferredSize => const Size.fromHeight(22);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final pct = (value.clamp(0.0, 1.0) * 100).round();
    return SizedBox(
      height: 22,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 12, bottom: 3),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Importing… $pct%',
                style: TextStyle(fontSize: 11, color: t.mutedForeground, fontWeight: FontWeight.w500),
              ),
            ),
          ),
          LinearProgressIndicator(
            value: value == 0 ? null : value,
            minHeight: 3,
            backgroundColor: t.muted,
          ),
        ],
      ),
    );
  }
}
