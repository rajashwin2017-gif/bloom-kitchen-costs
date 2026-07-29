import 'dart:developer' as dev;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps Supabase Auth. The website has no auth today (open RLS) — this is
/// the net-new piece for mobile, added on the same Supabase project rather
/// than standing up a separate identity system.
class AuthRepository {
  final SupabaseClient _client;

  AuthRepository(this._client);

  Session? get currentSession => _client.auth.currentSession;
  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  /// Returns `true` if sign-up produced an active session (auto-signed-in),
  /// `false` if the project requires email confirmation before the account
  /// can log in.
  Future<bool> signUp({required String email, required String password}) async {
    try {
      dev.log('Attempting signUp for $email', name: 'AuthRepository');
      final res = await _client.auth.signUp(email: email, password: password);
      if (res.user == null) {
        throw const AuthFailure('Sign up failed. Please try again.');
      }
      dev.log('SignUp successful for $email (session: ${res.session != null})', name: 'AuthRepository');
      return res.session != null;
    } on AuthException catch (e) {
      dev.log('SignUp error for $email: ${e.message}', name: 'AuthRepository', error: e);
      throw AuthFailure(e.message);
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      dev.log('Attempting signIn for $email', name: 'AuthRepository');
      await _client.auth.signInWithPassword(email: email, password: password);
      dev.log('SignIn successful for $email', name: 'AuthRepository');
    } on AuthException catch (e) {
      dev.log('SignIn error for $email: ${e.message}', name: 'AuthRepository', error: e);
      throw AuthFailure(e.message);
    }
  }

  Future<void> signOut() async {
    dev.log('Signing out...', name: 'AuthRepository');
    await _client.auth.signOut();
  }
}

class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}
