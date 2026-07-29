import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injector.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/kitchen_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/kitchen/bloc/kitchen_bloc.dart';
import 'services/notification_service.dart';

class ZenChefApp extends StatefulWidget {
  const ZenChefApp({super.key});

  @override
  State<ZenChefApp> createState() => _ZenChefAppState();
}

class _ZenChefAppState extends State<ZenChefApp> {
  late final AuthBloc _authBloc;
  late final KitchenBloc _kitchenBloc;
  late final GoRouter _router;
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(getIt<AuthRepository>());
    _kitchenBloc = KitchenBloc(getIt<KitchenRepository>());
    _router = buildRouter(_authBloc);
  }

  @override
  void dispose() {
    _authBloc.close();
    _kitchenBloc.close();
    super.dispose();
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
