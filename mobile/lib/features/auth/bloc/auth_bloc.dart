import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/error_messages.dart';
import '../../../data/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription<AuthSessionChanged>? _authSub;

  AuthBloc(this._authRepository) : super(const AuthState.unknown()) {
    on<AuthSessionChanged>(_onSessionChanged);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthLogOutRequested>(_onLogOutRequested);
    on<AuthMessageCleared>((event, emit) => emit(state.copyWith(clearError: true, clearSuccess: true)));

    _authSub = _authRepository.onAuthStateChange
        .map((authState) => AuthSessionChanged(authState.session))
        .listen((event) => add(event));

    // Seed with whatever session already exists on cold start.
    add(AuthSessionChanged(_authRepository.currentSession));
  }

  void _onSessionChanged(AuthSessionChanged event, Emitter<AuthState> emit) {
    if (event.session != null) {
      emit(state.copyWith(status: AuthStatus.authenticated, user: event.session!.user));
    } else {
      emit(state.copyWith(status: AuthStatus.unauthenticated, clearUser: true));
    }
  }

  Future<void> _onLoginRequested(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    try {
      await _authRepository.signIn(email: event.email, password: event.password);
      emit(state.copyWith(isSubmitting: false));
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: friendlyErrorMessage(e)));
    }
  }

  Future<void> _onSignUpRequested(AuthSignUpRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    try {
      final signedIn = await _authRepository.signUp(email: event.email, password: event.password);
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: signedIn ? null : 'Account created! Check your email to verify it, then sign in.',
      ));
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: friendlyErrorMessage(e)));
    }
  }

  Future<void> _onLogOutRequested(AuthLogOutRequested event, Emitter<AuthState> emit) async {
    await _authRepository.signOut();
  }

  @override
  Future<void> close() {
    _authSub?.cancel();
    return super.close();
  }
}
