import 'dart:developer';

import 'package:bloc_examples/profile/bloc/profile_event.dart';
import 'package:bloc_examples/profile/bloc/profile_state.dart';
import 'package:bloc_examples/profile/data/profile_services.dart';
import 'package:bloc_examples/profile/models/profile_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileServices services = ProfileServices();

  ProfileBloc() : super(ProfileState()) {
    on<FetchProfile>(_fetchProfile);
    on<UpdateProfile>(_updateProfile);
  }

  Future<void> _fetchProfile(
    FetchProfile event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      ProfileModel? profile = await services.getProfile();

      emit(state.copyWith(status: ProfileStatus.success, profile: profile));
      log('address $profile');
    } catch (e) {
      log('getting error in profile $e');
    }
  }

  Future<bool> _updateProfile(
    UpdateProfile event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      // ProfileModel? profile = await services.getProfile();
      ProfileModel newData = event.newProfile;

      await services.setProfile(profile: newData);
      emit(
        state.copyWith(
          status: ProfileStatus.profileAddSuccess,
          profile: newData,
        ),
      );

      return true;
    } catch (e) {
      log('getting error in add address $e');
      return false;
    }
  }
}
