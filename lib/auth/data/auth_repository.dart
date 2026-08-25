import 'dart:developer';

import 'package:bloc_examples/profile/data/profile_services.dart';
import 'package:bloc_examples/profile/models/profile_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  final String accessToken;
  final String? refreshToken;
  final ProfileModel? user;

  const AuthSession({required this.accessToken, this.refreshToken, this.user});
}

class AuthRepository {
  ProfileServices profileServices = ProfileServices();

  Future<bool> loginCheck() async {
    final bool resp = await isLoggedIn();
    return resp;
  }

  Future<ProfileModel?> checkUser() async {
    final ProfileModel? respProfile = await profileServices.getProfile();

    if (respProfile != null) {
      return respProfile;
    } else {
      return null;
    }
  }

  Future<AuthSession?> signIn({
    required String email,
    required String password,
  }) async {
    final ProfileModel? resp = await profileServices.getProfile();

    if (resp != null) {
      log(
        "${resp.password == password} ${email == resp.email} // ${resp.password} $password $email ${resp.email}",
      );
      if (resp.password == password && email == resp.email) {
        await setLoggedIn(value: true);
        return AuthSession(accessToken: "", user: resp);
      } else {
        // return Exception("Credentials miss-match");
        throw Exception("Credentials miss-match");
      }
    } else {
      throw Exception("Something went wrong!");
    }
  }

  Future<AuthSession> signUp({
    required String name,
    required String number,
    required String email,
    required String password,
  }) async {
    final resp = await profileServices.setProfile(
      profile: ProfileModel(
        name: name,
        mobileNumber: number,
        email: email,
        password: password,
      ),
    );

    final bool respAuth = await setLoggedIn(value: true);

    if (resp && respAuth) {
      return AuthSession(
        accessToken: "",
        user: ProfileModel(
          name: name,
          mobileNumber: number,
          email: email,
          password: password,
        ),
      );
    } else {
      throw Exception("Something went wrong!");
    }
  }

  Future<bool> resetPassword({required ProfileModel profile}) async {
    try {
      final resp = await profileServices.setProfile(profile: profile);
      return resp;
    } catch (e, stackTree) {
      log("Error reset password $e $stackTree");
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      final bool resp = await setLoggedIn(value: false);
      return resp;
    } catch (e, stackTree) {
      log("Error Log out $e $stackTree");
      return false;
    }
  }

  Future<String?> currentToken() async {
    return null;
  }

  Future<bool> isLoggedIn() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final resp = prefs.getBool("isLogged") ?? false;
      log("get is logged $resp");
      return resp;
    } catch (e, stackTree) {
      log("error get isLogged $e $stackTree");
      return false;
    }
  }

  Future<bool> setLoggedIn({required bool value}) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final resp = await prefs.setBool("isLogged", value);
      log("set Logged in $value");
      isLoggedIn();
      return resp;
    } catch (e, stackTree) {
      log("error set isLogged $e $stackTree");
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
