import 'package:bloc_examples/profile/models/profile_model.dart';
import 'package:equatable/equatable.dart';

class AuthState extends Equatable {
  final bool loading;
  final bool authenticated;
  final ProfileModel? user;
  final String? error;
  final bool otpSent;
  final bool otpVerified;

  const AuthState({
    this.loading = false,
    this.authenticated = false,
    this.user,
    this.error,
    this.otpSent = false,
    this.otpVerified = false,
  });
  AuthState copyWith({
    bool? loading,
    bool? authenticated,
    ProfileModel? user,
    String? error,
    bool clearError = false,
    bool? otpSent,
    bool? otpVerified,
  }) => AuthState(
    loading: loading ?? this.loading,
    authenticated: authenticated ?? this.authenticated,
    user: user ?? this.user,
    error: clearError ? null : error ?? this.error,
    otpSent: otpSent ?? this.otpSent,
    otpVerified: otpVerified ?? this.otpVerified,
  );

  @override
  List<Object?> get props => [loading, authenticated, user, error];
}
