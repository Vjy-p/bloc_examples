import 'package:bloc_examples/profile/models/profile_model.dart';

abstract class ProfileEvent {}

class FetchProfile extends ProfileEvent {}

class UpdateProfile extends ProfileEvent {
  final ProfileModel newProfile;

  UpdateProfile(this.newProfile);
}
