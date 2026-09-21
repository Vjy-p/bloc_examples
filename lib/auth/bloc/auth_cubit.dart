import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:bloc_examples/auth/bloc/auth_state.dart';

import '../data/auth_repository.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthState());

  final AuthRepository repository = AuthRepository();

  Future<void> authCheckRequested() async {
    try {
      final resp = await repository.loginCheck();
      final respProfile = await repository.checkUser();
      emit(AuthState(authenticated: resp, user: respProfile));
    } catch (e) {
      emit(AuthState(error: e.toString()));
    }
  }

  Future<void> signUp({
    required String name,
    required number,
    required email,
    required String password,
  }) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final session = await repository.signUp(
        name: name,
        number: number,
        email: email,
        password: password,
      );
      emit(AuthState(authenticated: true, user: session.user));
    } catch (e) {
      emit(AuthState(error: e.toString()));
    }
  }

  Future<void> login({required String email, required String password}) async {
    emit(state.copyWith(loading: true, clearError: true));

    try {
      final session = await repository.signIn(email: email, password: password);
      if (session != null) {
        emit(
          AuthState(loading: false, authenticated: true, user: session.user),
        );
      } else {
        log("Something went wrong!");
        emit(const AuthState(loading: false, authenticated: false));
      }
    } catch (e, stackTree) {
      log("log in error $e, $stackTree");

      emit(
        AuthState(loading: false, authenticated: false, error: e.toString()),
      );
      authCheckRequested();
    }
  }

  Future<bool> resetPassword({required String password}) async {
    emit(state.copyWith(loading: true, clearError: true));

    try {
      bool returnValue = false;

      final respProfile = await repository.checkUser();

      if (respProfile != null) {
        respProfile.password = password;
        returnValue = await repository.resetPassword(profile: respProfile);

        if (returnValue) {
          emit(
            AuthState(loading: false, authenticated: false, user: respProfile),
          );
        }
        return returnValue;
      } else {
        log("Something went wrong!");
        emit(const AuthState(loading: false, authenticated: false));
      }
      return returnValue;
    } catch (e, stackTree) {
      log("reset error $e, $stackTree");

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
      log("send otp error $e, $stackTree");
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
      log("log out error $e, $stackTree");
      await authCheckRequested();
      return false;
    }
  }
}
