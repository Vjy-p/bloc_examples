import 'dart:convert';
import 'dart:developer';

import 'package:bloc_examples/profile/models/profile_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileServices {
  Future<ProfileModel?> getProfile() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final resp = prefs.getString("profile");
      log("get profile $resp");
      if (resp != null) {
        ProfileModel profile = ProfileModel.fromJson(
          jsonDecode(resp) as Map<String, dynamic>,
        );
        return profile;
      } else {
        return null;
      }
    } catch (e, stackTree) {
      log("error get profile $e $stackTree");
      return null;
    }
  }

  Future<bool> setProfile({required ProfileModel profile}) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final resp = await prefs.setString(
        "profile",
        (jsonEncode(profile)).toString(),
      );
      log("save profile ${profile.toString()}");
      return resp;
    } catch (e, stackTree) {
      log("error save profile $e $stackTree");
      return false;
    }
  }
}
