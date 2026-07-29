import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Mirrors `.stat-card` in src/index.css.
class StatCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? ringColor;

  const StatCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.ringColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(kRadius + 4),
        border: Border.all(color: ringColor ?? t.border, width: ringColor != null ? 1.5 : 1),
      ),
      child: child,
    );

    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(kRadius + 4),
      child: card,
    );
  }
}
