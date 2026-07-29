import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/stat_card.dart';

enum MetricTone { positive, negative, warning }

/// Mirrors `MetricCard` in Dashboard.tsx.
class MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String signalText;
  final MetricTone tone;

  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.signalText,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = switch (tone) {
      MetricTone.positive => t.profit,
      MetricTone.negative => t.loss,
      MetricTone.warning => t.warning,
    };
    return StatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
          const SizedBox(height: 10),
          Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: color, letterSpacing: -0.5)),
          const SizedBox(height: 6),
          Text(signalText, style: TextStyle(fontSize: 12, color: color.withValues(alpha: 0.85))),
        ],
      ),
    );
  }
}
