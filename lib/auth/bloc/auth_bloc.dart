import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../data/auth_repository.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}
class AuthCheckRequested extends AuthEvent {}
class AuthLoginRequested extends AuthEvent { final String email; final String password; const AuthLoginRequested(this.email, this.password); @override List<Object?> get props => [email, password]; }
class AuthLogoutRequested extends AuthEvent {}

class AuthState extends Equatable {
  final bool loading;
  final bool authenticated;
  final Map<String, dynamic>? user;
  final String? error;
  const AuthState({this.loading = false, this.authenticated = false, this.user, this.error});
  AuthState copyWith({bool? loading, bool? authenticated, Map<String, dynamic>? user, String? error, bool clearError = false}) => AuthState(
    loading: loading ?? this.loading,
    authenticated: authenticated ?? this.authenticated,
    user: user ?? this.user,
    error: clearError ? null : error ?? this.error,
  );
  @override List<Object?> get props => [loading, authenticated, user, error];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;
  AuthBloc(this.repository) : super(const AuthState()) {
    on<AuthCheckRequested>(_check);
    on<AuthLoginRequested>(_login);
    on<AuthLogoutRequested>(_logout);
  }

  Future<void> _check(AuthCheckRequested event, Emitter<AuthState> emit) async {
    final token = await repository.currentToken();
    emit(state.copyWith(authenticated: token != null && token.isNotEmpty));
  }

  Future<void> _login(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final session = await repository.signIn(email: event.email, password: event.password);
      emit(AuthState(authenticated: true, user: session.user));
    } catch (e) {
      emit(AuthState(error: e.toString()));
    }
  }

  Future<void> _logout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await repository.logout();
    emit(const AuthState());
  }
}
