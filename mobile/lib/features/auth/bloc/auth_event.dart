part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Fired once at app boot and whenever Supabase's own auth stream changes
/// (token refresh, sign-in elsewhere, sign-out).
class AuthSessionChanged extends AuthEvent {
  final Session? session;
  const AuthSessionChanged(this.session);

  @override
  List<Object?> get props => [session];
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthSignUpRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthSignUpRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthLogOutRequested extends AuthEvent {
  const AuthLogOutRequested();
}

class AuthMessageCleared extends AuthEvent {
  const AuthMessageCleared();
}
