import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:bloc_examples/auth/bloc/auth_state.dart';

import '../data/auth_repository.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthState()) {
    authCheckRequested();
  }

  final AuthRepository repository = AuthRepository();

  Future<void> authCheckRequested() async {
    emit(const AuthState(loading: true));
    final session = await repository.checkUser();
    log('auth check $session');
    emit(
      AuthState(
        authenticated: session.$2,
        user: session.$1?.user,
        error: session.$1?.message,
        loading: false,
      ),
    );
  }

  Future<void> signUp({
    required String name,
    required number,
    required email,
    required String password,
  }) async {
    emit(state.copyWith(loading: true, clearError: true));

    final resp = await repository.signUp(
      name: name,
      number: number,
      email: email,
      password: password,
    );
    log('sign up response ${resp?.user} ${resp?.message}');

    if (resp != null && resp.user != null) {
      emit(AuthState(loading: false, authenticated: true, user: resp.user));
    } else {
      emit(
        AuthState(
          loading: false,
          authenticated: false,
          error: resp?.message ?? 'Something went wrong!',
        ),
      );
    }
  }

  Future<void> login({required String email, required String password}) async {
    emit(state.copyWith(loading: true, clearError: true));

    final session = await repository.loginIn(email: email, password: password);

    if (session != null && session.user != null) {
      emit(AuthState(loading: false, authenticated: true, user: session.user));
    } else {
      log('error login ${session?.message}');
      emit(
        AuthState(
          loading: false,
          authenticated: false,
          error: session?.message,
        ),
      );
      authCheckRequested();
    }
  }

  Future<void> sendPasswordResetOtp({
    required String email,
    required String password,
  }) async {
    final resp = await repository.sendPasswordResetOtp(email);
    log('send otp error $resp');
    if (resp != null) {
      emit(state.copyWith(otpSent: false, error: resp.message));
    } else {
      emit(state.copyWith(otpSent: true));
    }
  }

  Future<bool> resetPassword({
    required String email,
    required otp,
    required String password,
  }) async {
    emit(state.copyWith(loading: true, clearError: true));

    try {
      bool returnValue = false;
      final resp = await repository.verifyOtp(email: email, otp: otp);
      if (resp.user != null) {
        final updateResp = await repository.updatePassword(password);
        if (updateResp.user != null) {
          returnValue = true;
        }
      }
      emit(state.copyWith(loading: false, clearError: true));
      return returnValue;
    } catch (e, stackTree) {
      log('reset error $e, $stackTree');
      emit(
        AuthState(loading: false, authenticated: false, error: e.toString()),
      );
      authCheckRequested();
      return false;
    }
  }

  Future<bool> sendOTP() async {
    try {
      return true;
    } catch (e, stackTree) {
      emit(AuthState(loading: false, error: e.toString()));
      log('send otp error $e, $stackTree');
      await authCheckRequested();
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      bool resp = await repository.logout();
      if (resp) {
        emit(const AuthState().copyWith(authenticated: false));
      }
      return resp;
    } catch (e, stackTree) {
      emit(AuthState(loading: false, error: e.toString()));
      log('log out error $e, $stackTree');
      await authCheckRequested();
      return false;
    }
  }
}
