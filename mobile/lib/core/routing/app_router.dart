import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/auth/view/login_page.dart';
import '../../features/auth/view/signup_page.dart';
import '../../features/dashboard/view/dashboard_page.dart';
import '../../features/ingredients/view/ingredients_page.dart';
import '../../features/menu_items/view/menu_items_page.dart';
import '../../features/recipes/view/recipe_form_page.dart';
import '../../features/recipes/view/recipes_page.dart';
import '../../features/menu_items/view/menu_item_form_page.dart';
import '../../features/settings/view/privacy_policy_page.dart';
import '../../features/settings/view/support_page.dart';
import '../../features/settings/view/settings_page.dart';
import '../../features/stock/view/stock_page.dart';
import '../widgets/app_shell.dart';

GoRouter buildRouter(AuthBloc authBloc, {GlobalKey<NavigatorState>? navigatorKey}) {
  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final status = authBloc.state.status;
      final loc = state.matchedLocation;
      final onAuthPage = loc == '/login' || loc == '/signup';
      final onPublicLegal = loc == '/privacy' || loc == '/support';

      if (status == AuthStatus.unknown) {
        return loc == '/splash' ? null : '/splash';
      }
      if (status == AuthStatus.unauthenticated) {
        return (onAuthPage || onPublicLegal) ? null : '/login';
      }
      // authenticated
      if (loc == '/splash' || onAuthPage) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const _SplashPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/signup', builder: (context, state) => const SignUpPage()),
      GoRoute(path: '/privacy', builder: (context, state) => const PrivacyPolicyPage()),
      GoRoute(path: '/support', builder: (context, state) => const SupportPage()),
      GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
      GoRoute(path: '/recipes/new', builder: (context, state) => const RecipeFormPage()),
      GoRoute(
        path: '/recipes/:id/edit',
        builder: (context, state) => RecipeFormPage(recipeId: state.pathParameters['id']),
      ),
      GoRoute(path: '/menu-items/new', builder: (context, state) => const MenuItemFormPage()),
      GoRoute(
        path: '/menu-items/:id/edit',
        builder: (context, state) => MenuItemFormPage(menuItemId: state.pathParameters['id']),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/', builder: (context, state) => const DashboardPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/ingredients', builder: (context, state) => const IngredientsPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/recipes', builder: (context, state) => const RecipesPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/menu-items', builder: (context, state) => const MenuItemsPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/stock', builder: (context, state) => const StockPage()),
          ]),
        ],
      ),
    ],
  );
}

class _SplashPage extends StatelessWidget {
  const _SplashPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

/// Bridges a Bloc's state stream into a [Listenable] so go_router can
/// re-evaluate `redirect` whenever AuthBloc's state changes.
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
