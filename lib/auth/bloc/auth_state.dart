import 'package:bloc_examples/profile/models/profile_model.dart';
import 'package:equatable/equatable.dart';

class AuthState extends Equatable {
  final bool loading;
  final bool authenticated;
  final ProfileModel? user;
  final String? error;

  const AuthState({
    this.loading = false,
    this.authenticated = false,
    this.user,
    this.error,
  });
  AuthState copyWith({
    bool? loading,
    bool? authenticated,
    ProfileModel? user,
    String? error,
    bool clearError = false,
  }) => AuthState(
    loading: loading ?? this.loading,
    authenticated: authenticated ?? this.authenticated,
    user: user ?? this.user,
    error: clearError ? null : error ?? this.error,
  );

  @override
  List<Object?> get props => [loading, authenticated, user, error];
}
