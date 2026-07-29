import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads the same Supabase project credentials the website uses
/// (VITE_SUPABASE_URL / VITE_SUPABASE_PUBLISHABLE_KEY in bloom-kitchen-costs/.env),
/// just without the Vite-specific env var prefix. See .env.example.
class Env {
  Env._();

  static String get supabaseUrl => dotenv.get('SUPABASE_URL');
  static String get supabaseAnonKey => dotenv.get('SUPABASE_ANON_KEY');
}
