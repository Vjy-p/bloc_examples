import 'package:bloc_examples/auth/views/screens/security_settings.dart';
import 'package:bloc_examples/profile/bloc/profile_bloc.dart';
import 'package:bloc_examples/profile/bloc/profile_event.dart';
import 'package:bloc_examples/profile/bloc/profile_state.dart';
import 'package:bloc_examples/profile/data/profile_services.dart';
import 'package:bloc_examples/profile/models/profile_model.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_loading.dart';
import 'package:bloc_examples/utils/custom_text_field.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _profileKey = GlobalKey<FormState>();
  TextEditingController nameController = TextEditingController();
  FocusNode nameFocus = FocusNode();

  TextEditingController mobileNumberController = TextEditingController();
  FocusNode mobileNumberFocus = FocusNode();

  TextEditingController emailController = TextEditingController();
  FocusNode emailFocus = FocusNode();

  String? imagePath;

  @override
  void initState() {
    super.initState();
    if (mounted) initialise();
  }

  Future<void> initialise() async {
    final userDetails = await ProfileServices().getProfile();
    nameController.text = userDetails?.name ?? "";
    mobileNumberController.text = userDetails?.mobileNumber ?? "";
    emailController.text = userDetails?.email ?? "";
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileNumberController.dispose();
    emailController.dispose();

    nameFocus.dispose();
    mobileNumberFocus.dispose();
    emailFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _profileKey,
      child: AuroraScaffold(
        title: "Profile",
        bottomNavigationBar: BottomAppBar(
          color: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          child: BlocConsumer<ProfileBloc, ProfileState>(
            listener: (context, state) {
              if (state.status == ProfileStatus.loading) {
                customLoading();
              } else {
                stopLoading();
              }
            },
            builder: (context, state) {
              return CustomButton(
                label: "Save",
                onPressed: state.status == ProfileStatus.loading
                    ? null
                    : () {
                        if (_profileKey.currentState?.validate() == true) {
                          context.read<ProfileBloc>().add(
                            UpdateProfile(
                              ProfileModel(
                                name: nameController.text.trim(),
                                mobileNumber: mobileNumberController.text
                                    .trim(),
                                email: emailController.text.trim(),
                              ),
                            ),
                          );
                          if (state.status == ProfileStatus.profileAddSuccess) {
                            Navigator.pop(context);
                          }
                        }
                      },
              );
            },
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          physics: const BouncingScrollPhysics(),
          child: Column(
            spacing: 18,
            children: [
              // Align(
              //   alignment: AlignmentGeometry.center,
              //   child: MaterialButton(
              //     minWidth: 100,
              //     height: 100,
              //     shape: const CircleBorder(),
              //     onPressed: () async {
              //       imagePath = await Navigator.push<String>(
              //         context,
              //         MaterialPageRoute(
              //           builder: (_) => BlocProvider(
              //             create: (_) => FaceCaptureCubit()..initialize(),
              //             child: const FaceCapturePage(),
              //           ),
              //         ),
              //       );
              //       if (imagePath != null) {
              //         log("image path $imagePath");
              //         setState(() {});
              //       }
              //     },
              //     child: imagePath != null
              //         ? Image.file(File(imagePath ?? ""), fit: BoxFit.cover)
              //         : const Icon(Icons.people_alt),
              //   ),
              // ),
              CustomTextField(
                label: "Full Name",
                icon: const Icon(Icons.person_2, color: AppColors.muted),
                controller: nameController,
                currentFocus: nameFocus,
                nextFocus: mobileNumberFocus,
              ),
              CustomTextField(
                label: "Mobile Number",
                icon: const Icon(Icons.phone_android, color: AppColors.muted),
                controller: mobileNumberController,
                currentFocus: mobileNumberFocus,
                nextFocus: emailFocus,
                isMobileNumber: true,
              ),
              CustomTextField(
                label: "Email",
                icon: const Icon(Icons.email, color: AppColors.muted),
                controller: emailController,
                currentFocus: emailFocus,
                isEmail: true,
              ),
              const SecuritySettings(),
            ],
          ),
        ),
      ),
    );
  }
}
