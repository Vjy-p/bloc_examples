import 'package:bloc_examples/profile/models/profile_model.dart';

enum ProfileStatus { initial, profileAddSuccess, loading, success, failure }

class ProfileState {
  final ProfileStatus status;
  final ProfileModel? profile;

  ProfileState({this.status = ProfileStatus.initial, this.profile});

  ProfileState copyWith({ProfileStatus? status, ProfileModel? profile}) {
    return ProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
    );
  }
}
