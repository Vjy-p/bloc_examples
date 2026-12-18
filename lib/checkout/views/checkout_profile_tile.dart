import 'package:bloc_examples/checkout/views/section_tile.dart';
import 'package:bloc_examples/profile/models/profile_model.dart';
import 'package:bloc_examples/profile/views/edit_profile_screen.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:flutter/material.dart';

class CheckoutProfileTile extends StatelessWidget {
  const CheckoutProfileTile({super.key, required this.profile});
  final ProfileModel? profile;

  @override
  Widget build(BuildContext context) {
    return (profile == null ||
            profile?.name == null ||
            profile?.mobileNumber == null ||
            profile?.email == null)
        ? CustomButton(
            onPressed: () {
              Navigator.of(context).push(
                (MaterialPageRoute(builder: (_) => const EditProfileScreen())),
              );
            },
            label: 'Add Profile',
          )
        : const SectionTile(
            title: 'DELIVERY METHOD',
            icon: Icons.local_shipping_outlined,
            text: 'Express delivery\nTomorrow · Free',
          );
  }
}
