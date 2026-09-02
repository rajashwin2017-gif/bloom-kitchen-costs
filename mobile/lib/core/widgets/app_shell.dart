import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';

typedef _Destination = ({IconData icon, IconData selectedIcon, String label});

const double _kGlassBarHeight = 62;
const double _kGlassBarSideMargin = 14;
const double _kGlassBarBottomMargin = 10;

/// Persistent bottom navigation across the 5 core screens — this mirrors the
/// mobile branch of `AppLayout.tsx` on the website, which already switches
/// to a bottom tab bar under its mobile breakpoint with these exact 5
/// destinations (Dashboard/Ingredients/Recipes/Menu/Stock).
///
/// On iOS the bar is rendered as a floating, translucent "liquid glass" pill
/// (matching the iOS 26 tab bar); every other platform keeps the standard
/// Material [NavigationBar].
class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  static const List<_Destination> _destinations = [
    (icon: Icons.space_dashboard_outlined, selectedIcon: Icons.space_dashboard, label: 'Dashboard'),
    (icon: Icons.inventory_2_outlined, selectedIcon: Icons.inventory_2, label: 'Ingredients'),
    (icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book, label: 'Recipes'),
    (icon: Icons.restaurant_outlined, selectedIcon: Icons.restaurant, label: 'Menu'),
    (icon: Icons.warehouse_outlined, selectedIcon: Icons.warehouse, label: 'Stock'),
  ];

  static bool _floating(BuildContext context) => Theme.of(context).platform == TargetPlatform.iOS;

  /// Extra bottom padding a scrollable page should add so its last item (and
  /// any FAB) clears the floating iOS tab bar, which is painted *over* the
  /// body. Returns 0 on platforms where the Scaffold reserves the nav bar's
  /// space in the normal way.
  static double bottomContentInset(BuildContext context) {
    if (!_floating(context)) return 0;
    return _kGlassBarHeight + _kGlassBarBottomMargin + 12 + MediaQuery.viewPaddingOf(context).bottom;
  }

  /// FAB placement for pages that have one. On iOS the FAB has to be lifted
  /// clear of the floating tab bar (which the body — and therefore the
  /// default FAB anchor — extends behind).
  static FloatingActionButtonLocation fabLocation(BuildContext context) =>
      _floating(context) ? const _FloatingBarFabLocation() : FloatingActionButtonLocation.endFloat;

  void _onSelected(int index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );

  @override
  Widget build(BuildContext context) {
    final floating = _floating(context);
    return Scaffold(
      extendBody: floating,
      body: navigationShell,
      bottomNavigationBar: floating
          ? _GlassNavBar(
              currentIndex: navigationShell.currentIndex,
              onSelected: _onSelected,
              destinations: _destinations,
            )
          : NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelected,
              destinations: [
                for (final d in _destinations)
                  NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: d.label),
              ],
            ),
    );
  }
}

/// `endFloat`, but raised so the FAB clears the floating glass tab bar.
class _FloatingBarFabLocation extends StandardFabLocation with FabEndOffsetX, FabFloatOffsetY {
  const _FloatingBarFabLocation();

  @override
  double getOffsetY(ScaffoldPrelayoutGeometry scaffoldGeometry, double adjustment) {
    return super.getOffsetY(scaffoldGeometry, adjustment) -
        (_kGlassBarHeight + _kGlassBarBottomMargin + 14);
  }
}

class _GlassNavBar extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onSelected;
  final List<_Destination> destinations;

  const _GlassNavBar({
    required this.currentIndex,
    required this.onSelected,
    required this.destinations,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(_kGlassBarHeight / 2);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: _kGlassBarBottomMargin),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _kGlassBarSideMargin),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.16),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: Container(
                height: _kGlassBarHeight,
                decoration: BoxDecoration(
                  color: t.background.withValues(alpha: isDark ? 0.55 : 0.72),
                  borderRadius: radius,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.55),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < destinations.length; i++)
                      Expanded(
                        child: _GlassNavItem(
                          data: destinations[i],
                          selected: i == currentIndex,
                          onTap: () => onSelected(i),
                          accent: t.sidebarPrimary,
                          idle: t.mutedForeground,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassNavItem extends StatelessWidget {
  final _Destination data;
  final bool selected;
  final VoidCallback onTap;
  final Color accent;
  final Color idle;

  const _GlassNavItem({
    required this.data,
    required this.selected,
    required this.onTap,
    required this.accent,
    required this.idle,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? accent : idle;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? data.selectedIcon : data.icon, size: 21, color: color),
            const SizedBox(height: 2),
            Text(
              data.label,
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: TextStyle(
                fontSize: 9,
                height: 1,
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
