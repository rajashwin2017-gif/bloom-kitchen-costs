import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/badge_chip.dart';
import '../../../core/widgets/item_row.dart';
import '../../../core/widgets/stat_card.dart';

class InsightItem {
  final String label;
  final String value;
  final BadgeTone tone;
  const InsightItem({required this.label, required this.value, required this.tone});
}

/// Mirrors `InsightCard` in Dashboard.tsx.
class InsightCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? detail;
  final List<InsightItem> items;

  const InsightCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.detail,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return StatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title.toUpperCase(),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
                    if (detail != null)
                      Text(detail!, style: TextStyle(fontSize: 10, color: t.mutedForeground)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final item in items)
            ItemRow(
              dotColor: switch (item.tone) {
                BadgeTone.danger => t.loss,
                BadgeTone.warning => t.warning,
                BadgeTone.success => t.profit,
              },
              title: Text(item.label, overflow: TextOverflow.ellipsis),
              trailing: BadgeChip(label: item.value, tone: item.tone),
            ),
        ],
      ),
    );
  }
}
