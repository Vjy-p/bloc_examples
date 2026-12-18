import 'dart:developer';

import 'package:bloc_examples/profile/data/profile_services.dart';
import 'package:bloc_examples/profile/models/profile_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase/supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

class AuthSession {
  final String accessToken;
  final String? refreshToken;
  final ProfileModel? user;
  final String? message;

  const AuthSession({
    required this.accessToken,
    this.refreshToken,
    this.user,
    this.message,
  });
}

class AuthRepository {
  ProfileServices profileServices = ProfileServices();
  final sbClient = sb.Supabase.instance.client;

  Future<(AuthSession?, bool)> checkUser() async {
    try {
      final currentUser = sbClient.auth.currentUser;
      ProfileModel? user;
      bool isLogged = await isLoggedIn();

      log('current user $currentUser');

      if (currentUser != null) {
        final sbResp = await sbClient
            .from('profiles')
            .select()
            .eq('id', currentUser.id)
            .maybeSingle();
        log('get user details $sbResp');

        if (sbResp != null) {
          user = ProfileModel.fromJson(sbResp);
        } else {
          user = await profileServices.getProfile();
        }

        return (AuthSession(accessToken: '', user: user), isLogged);
      } else {
        user = await profileServices.getProfile();
        return (AuthSession(accessToken: '', user: user), isLogged);
      }
    } on PostgrestException catch (e, stackTree) {
      log('error get profile $e $stackTree');
      return (AuthSession(accessToken: '', message: e.message), false);
    }
  }

  Future<AuthSession?> loginIn({
    required String email,
    required String password,
  }) async {
    try {
      final sbResp = await sbClient.auth.signInWithPassword(
        email: email,
        password: password,
      );

      log('login sb : ${sbResp.user?.toJson()}');

      final currentUser = sbClient.auth.currentUser;
      ProfileModel? user;
      log('current user $currentUser');

      if (sbResp.user != null) {
        final sbRespProfile = await sbClient
            .from('profiles')
            .select()
            .eq('id', sbResp.user?.id ?? '')
            .maybeSingle();
        log('get user details $sbRespProfile');
        await profileServices.setProfile(
          profile: ProfileModel(
            name: '',
            mobileNumber: sbResp.user?.phone ?? '',
            email: sbResp.user?.email ?? '',
          ),
        );
        if (sbRespProfile != null) {
          user = ProfileModel.fromJson(sbRespProfile);
        } else {
          user = await profileServices.getProfile();
        }

        if (user != null) {
          await setLoggedIn(value: true);
          return AuthSession(accessToken: '', user: user);
        } else {
          await setLoggedIn(value: false);
          return const AuthSession(
            accessToken: '',
            message: 'Something went wrong!',
          );
        }

        // if (sbRespProfile != null) {
        //   final signResp = await profileServices.setProfile(
        //     profile: ProfileModel(
        //       name: sbResp.user?.n,
        //       mobileNumber: number,
        //       email: email,
        //       password: password,
        //     ),
        //   );
        // }

        // final ProfileModel? resp = await profileServices.getProfile();
        // log("login  resp :$sbResp");

        // if (resp != null) {
        //   await setLoggedIn(value: true);
        //   return AuthSession(accessToken: "", user: resp);
        // } else {
        //   return const AuthSession(
        //     accessToken: "",
        //     message: "Something went wrong!",
        //   );
        // }
      } else {
        await setLoggedIn(value: false);
        return const AuthSession(
          accessToken: '',
          message: 'Something went wrong!',
        );
      }
    } on AuthException catch (e, stackTree) {
      log('login error $e $stackTree');
      return AuthSession(accessToken: '', message: e.message);
    }
  }

  Future<AuthSession?> signUp({
    required String name,
    required String number,
    required String email,
    required String password,
  }) async {
    try {
      final sbResp = await sbClient.auth.signUp(
        email: email,
        password: password,
      );

      if (sbResp.user != null) {
        final resp = await profileServices.setProfile(
          profile: ProfileModel(
            name: name,
            mobileNumber: number,
            email: email,
            password: password,
          ),
        );
        if (resp) {
          await setLoggedIn(value: true);
        }
        // final bool respAuth = await setLoggedIn(value: true);
        // if (resp && respAuth) {
        //   return authSession;
        // } else {
        //   authSession.copyWith(message: "");
        //   return authSession;
        // }

        return AuthSession(
          accessToken: '',
          user: ProfileModel(
            name: name,
            mobileNumber: number,
            email: email,
            password: password,
          ),
        );
      } else {
        await setLoggedIn(value: false);

        return const AuthSession(
          accessToken: '',
          message: 'Something went wrong!',
        );
      }
    } on AuthException catch (e, stackTree) {
      log('sign up error $e $stackTree');
      return AuthSession(accessToken: '', message: e.message);
    }
  }

  Future<AuthApiException?> sendPasswordResetOtp(String email) async {
    try {
      await sbClient.auth.resetPasswordForEmail(email);
      return null;
    } on AuthApiException catch (e, stackTree) {
      log('Error send to reset password repo $e $stackTree');
      return AuthApiException(e.message);
    }
  }

  Future<AuthResponse> verifyOtp({
    required String email,
    required String otp,
  }) async {
    return await sbClient.auth.verifyOTP(
      email: email,
      token: otp,
      type: OtpType.recovery,
    );
  }

  Future<UserResponse> updatePassword(String newPassword) async {
    return await sbClient.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  Future<bool> logout() async {
    try {
      await sbClient.auth.signOut();
      final bool resp = await setLoggedIn(value: false);
      return resp;
    } on AuthApiException catch (e, stackTree) {
      log('Error Log out $e $stackTree');
      return false;
    }
  }

  Future<String?> currentToken() async {
    return null;
  }

  Future<bool> isLoggedIn() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final resp = prefs.getBool('isLogged') ?? false;
      log('get is logged $resp');
      return resp;
    } catch (e, stackTree) {
      log('error get isLogged $e $stackTree');
      return false;
    }
  }

  Future<bool> setLoggedIn({required bool value}) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final resp = await prefs.setBool('isLogged', value);
      log('set Logged in $value');
      isLoggedIn();
      return resp;
    } catch (e, stackTree) {
      log('error set isLogged $e $stackTree');
      return false;
    }
  }
}

// class RemoteAuthRepository implements AuthRepository {
//   final ApiClient api;
//   final AuthTokenStore tokens;

//   RemoteAuthRepository({required this.api, AuthTokenStore? tokens})
//     : tokens = tokens ?? AuthTokenStore();

//   @override
//   Future<AuthSession> signIn({
//     required String email,
//     required String password,
//   }) async {
//     final data = await api.post(
//       '/auth/login',
//       body: {'email': email, 'password': password},
//     );
//     final map = Map<String, dynamic>.from(data as Map);
//     final token = (map['accessToken'] ?? map['token'] ?? '').toString();
//     if (token.isEmpty) {
//       throw StateError(
//         'Authentication response did not contain an access token.',
//       );
//     }
//     await tokens.save(
//       accessToken: token,
//       refreshToken: map['refreshToken']?.toString(),
//     );
//     return AuthSession(
//       accessToken: token,
//       refreshToken: map['refreshToken']?.toString(),
//       user: ProfileModel.fromJson(map['user']),
//     );
//   }

//   @override
//   Future<AuthSession> signUp({
//     required String name,
//     required String email,
//     required String password,
//   }) async {
//     final data = await api.post(
//       '/auth/register',
//       body: {'name': name, 'email': email, 'password': password},
//     );
//     final map = Map<String, dynamic>.from(data as Map);
//     final token = (map['accessToken'] ?? map['token'] ?? '').toString();
//     if (token.isEmpty) {
//       throw StateError(
//         'Registration response did not contain an access token.',
//       );
//     }
//     await tokens.save(
//       accessToken: token,
//       refreshToken: map['refreshToken']?.toString(),
//     );
//     return AuthSession(
//       accessToken: token,
//       refreshToken: map['refreshToken']?.toString(),
//       user: ProfileModel.fromJson(map['user']),
//     );
//   }

//   @override
//   Future<void> logout() => tokens.clear();

//   @override
//   Future<String?> currentToken() => tokens.accessToken;
// }
