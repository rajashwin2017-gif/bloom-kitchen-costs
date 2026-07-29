import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Persistent bottom navigation across the 5 core screens — this mirrors the
/// mobile branch of `AppLayout.tsx` on the website, which already switches
/// to a bottom tab bar under its mobile breakpoint with these exact 5
/// destinations (Dashboard/Ingredients/Recipes/Menu/Stock).
class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  static const _destinations = [
    (icon: Icons.space_dashboard_outlined, selectedIcon: Icons.space_dashboard, label: 'Dashboard'),
    (icon: Icons.inventory_2_outlined, selectedIcon: Icons.inventory_2, label: 'Ingredients'),
    (icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book, label: 'Recipes'),
    (icon: Icons.restaurant_outlined, selectedIcon: Icons.restaurant, label: 'Menu'),
    (icon: Icons.warehouse_outlined, selectedIcon: Icons.warehouse, label: 'Stock'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          for (final d in _destinations)
            NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: d.label),
        ],
      ),
    );
  }
}
