import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum BadgeTone { success, warning, danger }

/// Mirrors `.badge-success` / `.badge-warning` / `.badge-danger` in
/// src/index.css.
class BadgeChip extends StatelessWidget {
  final String label;
  final BadgeTone tone;

  const BadgeChip({super.key, required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = switch (tone) {
      BadgeTone.success => t.profit,
      BadgeTone.warning => t.warning,
      BadgeTone.danger => t.loss,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
