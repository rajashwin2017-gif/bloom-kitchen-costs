import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:supabase_flutter/supabase_flutter.dart' as gotrue show AuthState;

import 'package:costchef_mobile/data/repositories/auth_repository.dart';
import 'package:costchef_mobile/features/auth/bloc/auth_bloc.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSession extends Mock implements Session {}

class MockUser extends Mock implements User {}

void main() {
  late MockAuthRepository repository;
  late StreamController<gotrue.AuthState> authStateController;

  setUp(() {
    repository = MockAuthRepository();
    authStateController = StreamController<gotrue.AuthState>.broadcast();
    when(() => repository.onAuthStateChange).thenAnswer((_) => authStateController.stream);
    when(() => repository.currentSession).thenReturn(null);
  });

  tearDown(() => authStateController.close());

  blocTest<AuthBloc, AuthState>(
    'starts unauthenticated when there is no existing session',
    build: () => AuthBloc(repository),
    expect: () => [
      isA<AuthState>().having((s) => s.status, 'status', AuthStatus.unauthenticated),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'becomes authenticated once Supabase reports a session',
    build: () {
      final session = MockSession();
      final user = MockUser();
      when(() => user.id).thenReturn('user-1');
      when(() => session.user).thenReturn(user);
      when(() => repository.currentSession).thenReturn(null);
      return AuthBloc(repository)..add(AuthSessionChanged(session));
    },
    expect: () => [
      isA<AuthState>().having((s) => s.status, 'status', AuthStatus.unauthenticated),
      isA<AuthState>().having((s) => s.status, 'status', AuthStatus.authenticated),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'surfaces a login failure without throwing',
    build: () {
      when(() => repository.signIn(email: any(named: 'email'), password: any(named: 'password')))
          .thenThrow(const AuthFailure('Invalid login credentials'));
      return AuthBloc(repository);
    },
    act: (bloc) => bloc.add(const AuthLoginRequested(email: 'a@b.com', password: 'wrong')),
    skip: 1, // initial unauthenticated emission
    expect: () => [
      isA<AuthState>().having((s) => s.isSubmitting, 'isSubmitting', true),
      isA<AuthState>().having((s) => s.errorMessage, 'errorMessage', 'Invalid login credentials'),
    ],
  );
}
