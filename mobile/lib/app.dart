import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injector.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/widgets/update_dialog.dart';
import 'data/models/app_release.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/kitchen_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/kitchen/bloc/kitchen_bloc.dart';
import 'services/notification_service.dart';
import 'services/update_service.dart';

/// Debug-only preview of the update prompt without a matching `app_releases`
/// row: `flutter run --dart-define=forceUpdate=optional` (or `=required`).
const _forceUpdate = String.fromEnvironment('forceUpdate');

class ZenChefApp extends StatefulWidget {
  const ZenChefApp({super.key});

  @override
  State<ZenChefApp> createState() => _ZenChefAppState();
}

class _ZenChefAppState extends State<ZenChefApp> with WidgetsBindingObserver {
  late final AuthBloc _authBloc;
  late final KitchenBloc _kitchenBloc;
  late final GoRouter _router;
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  final _rootNavigatorKey = GlobalKey<NavigatorState>();

  /// The dismissible "update available" prompt is shown at most once per app
  /// session; a blocking "update required" prompt re-appears on every resume
  /// until the user actually updates.
  bool _optionalUpdateShown = false;
  bool _updateDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authBloc = AuthBloc(getIt<AuthRepository>());
    _kitchenBloc = KitchenBloc(getIt<KitchenRepository>());
    _router = buildRouter(_authBloc, navigatorKey: _rootNavigatorKey);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdate());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authBloc.close();
    _kitchenBloc.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkForUpdate();
  }

  Future<void> _checkForUpdate() async {
    if (_updateDialogOpen) return;

    final check = await _resolveUpdateCheck();
    if (!mounted || check.severity == UpdateSeverity.none) return;
    if (check.severity == UpdateSeverity.optional && _optionalUpdateShown) return;

    final navContext = _rootNavigatorKey.currentContext;
    if (navContext == null || !navContext.mounted) return;

    _updateDialogOpen = true;
    if (check.severity == UpdateSeverity.optional) _optionalUpdateShown = true;
    try {
      await showUpdateDialog(
        navContext,
        check,
        getIt<UpdateService>().storeUrlFor(check.release),
      );
    } finally {
      _updateDialogOpen = false;
    }
  }

  Future<UpdateCheck> _resolveUpdateCheck() async {
    if (kDebugMode && _forceUpdate.isNotEmpty) {
      return UpdateCheck.forTest(
        _forceUpdate == 'required' ? UpdateSeverity.required : UpdateSeverity.optional,
        const AppRelease(
          platform: 'preview',
          minBuild: 0,
          latestBuild: 1 << 30,
          latestVersion: 'preview',
          storeUrl: '',
          notes: 'This is a preview of the in-app update prompt.',
        ),
      );
    }
    return getIt<UpdateService>().check();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: _kitchenBloc),
        BlocProvider(create: (_) => ThemeCubit()),
      ],
      child: MultiBlocListener(
        listeners: [
          // Load kitchen data once the user is signed in (there's nothing to
          // read from the backend before that — every table requires auth).
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) => previous.status != current.status,
            listener: (context, state) {
              if (state.status == AuthStatus.authenticated) {
                context.read<KitchenBloc>().add(const LoadKitchenData());
              }
            },
          ),
          // Low-stock local notifications: purely derived from data already
          // in KitchenBloc, no backend push infrastructure involved.
          BlocListener<KitchenBloc, KitchenState>(
            listenWhen: (previous, current) => previous.ingredients != current.ingredients,
            listener: (context, state) => getIt<NotificationService>().checkLowStock(state.ingredients),
          ),
          // Every ingredient/recipe/menu-item/stock mutation goes through
          // KitchenBloc from a form or list screen that then pops/navigates
          // right away (fire-and-forget), so this is the one place that can
          // reliably surface whether it actually succeeded — using the
          // scaffoldMessengerKey since this listener sits above MaterialApp
          // and has no Scaffold/Navigator ancestor of its own.
          BlocListener<KitchenBloc, KitchenState>(
            listenWhen: (previous, current) =>
                previous.error != current.error || previous.successMessage != current.successMessage,
            listener: (context, state) {
              final messenger = _scaffoldMessengerKey.currentState;
              // The messenger's own context is inside MaterialApp (this
              // listener's `context` is not), so Theme.of needs to go
              // through it rather than the context this callback received.
              final themeContext = _scaffoldMessengerKey.currentContext;
              if (messenger == null || themeContext == null) return;
              if (state.error != null) {
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(
                    content: Text(state.error!),
                    backgroundColor: Theme.of(themeContext).colorScheme.error,
                  ));
                context.read<KitchenBloc>().add(const KitchenMessageCleared());
              } else if (state.successMessage != null) {
                final tokens = Theme.of(themeContext).extension<AppColorsExtension>()!.tokens;
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(
                    content: Text(state.successMessage!, style: const TextStyle(color: Colors.white)),
                    backgroundColor: tokens.profit,
                  ));
                context.read<KitchenBloc>().add(const KitchenMessageCleared());
              }
            },
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp.router(
              title: 'Zen Chef',
              debugShowCheckedModeBanner: false,
              scaffoldMessengerKey: _scaffoldMessengerKey,
              themeMode: themeMode,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
