import 'dart:developer' as dev;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/di/injector.dart';
import 'core/env/env.dart';
import 'core/utils/app_bloc_observer.dart';
import 'services/notification_service.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Fix for "Connection closed before full header was received" errors on some Android devices/emulators
  HttpOverrides.global = MyHttpOverrides();

  Bloc.observer = AppBlocObserver();

  dev.log('Loading environment variables...', name: 'Main');
  await dotenv.load(fileName: '.env');
  
  dev.log('Initializing Supabase...', name: 'Main');
  await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabaseAnonKey);

  dev.log('Configuring dependencies...', name: 'Main');
  configureDependencies();
  
  dev.log('Initializing NotificationService...', name: 'Main');
  await getIt<NotificationService>().init();

  dev.log('Starting app...', name: 'Main');
  runApp(const ZenChefApp());
}
