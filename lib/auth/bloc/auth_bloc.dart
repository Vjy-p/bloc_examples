import 'package:bloc/bloc.dart';
import 'package:bloc_examples/auth/bloc/auth_event.dart';
import 'package:bloc_examples/auth/bloc/auth_state.dart';

import '../data/auth_repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository = AuthRepository();

  AuthBloc() : super(const AuthState()) {
    on<AuthCheckRequested>(_check);
    on<AuthSignUpRequested>(_signUp);
    on<AuthLoginRequested>(_login);
    on<AuthLogoutRequested>(_logout);
  }

  Future<void> _check(AuthCheckRequested event, Emitter<AuthState> emit) async {
    try {
      final resp = await repository.loginCheck();
      final respProfile = await repository.checkUser();
      emit(AuthState(authenticated: resp, user: respProfile));
    } catch (e) {
      emit(AuthState(error: e.toString()));
    }
  }

  Future<void> _signUp(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final session = await repository.signUp(
        name: event.name,
        number: event.number,
        email: event.email,
        password: event.password,
      );
      emit(AuthState(authenticated: true, user: session.user));
    } catch (e) {
      emit(AuthState(error: e.toString()));
    }
  }

  Future<void> _login(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final session = await repository.signIn(
        email: event.email,
        password: event.password,
      );
      emit(AuthState(authenticated: true, user: session.user));
    } catch (e) {
      emit(AuthState(error: e.toString()));
    }
  }

  Future<void> _logout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await repository.logout();
    emit(const AuthState());
  }
}
