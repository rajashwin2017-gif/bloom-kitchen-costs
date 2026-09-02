import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/kitchen_repository.dart';
import '../../services/notification_service.dart';
import '../../services/update_service.dart';

final getIt = GetIt.instance;

/// Registers repositories/services once Supabase has been initialized in
/// main.dart. Kept intentionally simple (no codegen) since the dependency
/// graph is small — a handful of singletons, not a large DI surface.
void configureDependencies() {
  final client = Supabase.instance.client;

  getIt.registerLazySingleton<SupabaseClient>(() => client);
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepository(client));
  getIt.registerLazySingleton<KitchenRepository>(() => KitchenRepository(client));
  getIt.registerLazySingleton<NotificationService>(() => NotificationService());
  getIt.registerLazySingleton<UpdateService>(() => UpdateService(client));
}
