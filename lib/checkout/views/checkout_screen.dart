import 'package:bloc_examples/address/bloc/address_bloc.dart';
import 'package:bloc_examples/address/views/address_screen.dart';
import 'package:bloc_examples/cart/bloc/cart_event.dart';
import 'package:bloc_examples/home_screen.dart';
import 'package:bloc_examples/orders/bloc/order_bloc.dart';
import 'package:bloc_examples/orders/bloc/order_event.dart';
import 'package:bloc_examples/profile/bloc/profile_bloc.dart';
import 'package:bloc_examples/profile/models/profile_model.dart';
import 'package:bloc_examples/profile/views/edit_profile_screen.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cart/bloc/cart_bloc.dart';
import '../../utils/widgets/aurora_scaffold.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int step = 0;
  List<String> address = [];
  ProfileModel? profile;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartBloc>().state;
    address = context.watch<AddressBloc>().state.address;
    profile = context.watch<ProfileBloc>().state.profile;

    return AuroraScaffold(
      title: 'CHECKOUT',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
        child: Column(
          children: [
            Row(
              children: List.generate(
                4,
                (i) => Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: i == 3 ? 0 : 6),
                    height: 3,
                    color: i <= step ? AppColors.cyan : Colors.white12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            GlassCard(child: _body()),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                children: [
                  _priceRow('SUBTOTAL', cart.totalPrice),
                  _priceRow('DELIVERY', 0),
                  _priceRow('TOTAL', cart.totalPrice, strong: true),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                label: step == 3 ? 'PLACE ORDER' : 'CONTINUE',
                onPressed: () {
                  switch (step) {
                    case 0:
                      if (address.isNotEmpty) {
                        step++;
                        setState(() {});
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.circular(12),
                            ),
                            // margin: EdgeInsets.all(16),
                            padding: EdgeInsets.all(16),
                            content: Text("Add Address"),
                          ),
                        );
                      }
                      break;
                    case 1:
                      if (profile != null &&
                          profile?.name != null &&
                          profile?.mobileNumber != null &&
                          profile?.email != null) {
                        step++;
                        setState(() {});
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.circular(12),
                            ),
                            // margin: EdgeInsets.all(16),
                            padding: EdgeInsets.all(16),
                            content: Text("Update Profile"),
                          ),
                        );
                      }
                      break;
                    case 2:
                      step++;
                      setState(() {});
                      break;
                    case 3:
                      context.read<OrderBloc>().add(
                        PlaceOrder(cart.cartProducts),
                      );
                      context.read<CartBloc>().add(ClearCart());
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => HomeScreen(index: 2),
                        ),
                      );
                      break;
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    switch (step) {
      case 0:
        return address.isEmpty
            ? CustomButton(
                onPressed: () {
                  Navigator.of(
                    context,
                  ).push((MaterialPageRoute(builder: (_) => AddressScreen())));
                },
                label: "Add Address",
              )
            : _Section(
                title: 'DELIVERY ADDRESS',
                icon: Icons.location_on_outlined,
                text: address.first,
              );
      case 1:
        return (profile == null ||
                profile?.name == null ||
                profile?.mobileNumber == null ||
                profile?.email == null)
            ? CustomButton(
                onPressed: () {
                  Navigator.of(context).push(
                    (MaterialPageRoute(builder: (_) => EditProfileScreen())),
                  );
                },
                label: "Add Profile",
              )
            : const _Section(
                title: 'DELIVERY METHOD',
                icon: Icons.local_shipping_outlined,
                text: 'Express delivery\nTomorrow · Free',
              );
      case 2:
        return const _Section(
          title: 'PAYMENT METHOD',
          icon: Icons.account_balance_wallet_outlined,
          text: 'UPI\n•••• vijay@upi',
        );
      default:
        return const _Section(
          title: 'REVIEW',
          icon: Icons.verified_outlined,
          text: 'Everything looks good. Ready to place your order.',
        );
    }
  }

  Widget _priceRow(String label, double value, {bool strong = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Text(label, style: Theme.of(context).textTheme.labelLarge),
            const Spacer(),
            Text(
              '\$${value.toStringAsFixed(2)}',
              style: strong
                  ? Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: AppColors.cyan)
                  : Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final String text;
  const _Section({required this.title, required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: AppColors.cyan),
      ),
      const SizedBox(height: 14),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.cyan),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    ],
  );
}
