import 'package:bloc_examples/address/bloc/address_bloc.dart';
import 'package:bloc_examples/cart/bloc/cart_event.dart';
import 'package:bloc_examples/checkout/views/checkout_address_tile.dart';
import 'package:bloc_examples/checkout/views/checkout_profile_tile.dart';
import 'package:bloc_examples/checkout/views/checkout_review_tile.dart';
import 'package:bloc_examples/home_screen.dart';
import 'package:bloc_examples/payments/bloc/payment_bloc.dart';
import 'package:bloc_examples/payments/bloc/payment_event.dart';
import 'package:bloc_examples/payments/bloc/payment_life_cycle.dart';
import 'package:bloc_examples/payments/bloc/payment_state.dart';
import 'package:bloc_examples/payments/models/payment_status.dart';
import 'package:bloc_examples/products/models/product_model.dart';
import 'package:bloc_examples/profile/bloc/profile_bloc.dart';
import 'package:bloc_examples/profile/models/profile_model.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_toast.dart';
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
  late final PaymentLifecycleObserver _lifecycleObserver;

  int step = 0;
  List<String> address = [];
  ProfileModel? profile;
  bool isExit = false;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<PaymentBloc>();
    _lifecycleObserver = PaymentLifecycleObserver(bloc);
    _lifecycleObserver.start();
  }

  @override
  void dispose() {
    _lifecycleObserver.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartBloc>().state;
    address = context.watch<AddressBloc>().state.address;
    profile = context.watch<ProfileBloc>().state.profile;

    return BlocBuilder<PaymentBloc, PaymentState>(
      // create: (_) => PaymentBloc(),
      builder: (context, state) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          // if (didPop) return;
          final state = context.read<PaymentBloc>().state;

          if (state.status == PaymentStatus.pending ||
              state.status == PaymentStatus.refundPending ||
              state.isLoading) {
            isExit = await openExitDialog();
          } else {
            isExit = true;
          }
          if (isExit && mounted) {
            Navigator.of(context).pop();
          }
          // final bool isExit = await openExitDialog();
          // if (isExit) {
          //    Navigator.of(context).pop();
          // }
        },
        child: AuroraScaffold(
          title: 'CHECKOUT',
          backButton: BackButton(
            onPressed: () async {
              if (step > 0) {
                step--;
                setState(() {});
              } else {
                if (state.status == PaymentStatus.pending ||
                    state.status == PaymentStatus.refundPending ||
                    state.isLoading) {
                  isExit = await openExitDialog();
                } else {
                  isExit = true;
                }
                if (isExit && mounted) {
                  Navigator.of(context).pop();
                }
              }
            },
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            child: Column(
              children: [
                Row(
                  children: List.generate(
                    3,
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
                GlassCard(
                  child: step == 2
                      ? const CheckoutReviewTile()
                      : step == 1
                      ? CheckoutProfileTile(profile: profile)
                      : CheckoutAddressTile(address: address),
                ),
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
                  child: step == 2
                      ? payButton(
                          profile: profile!,
                          products: cart.cartProducts,
                          totalPrice: cart.totalPrice,
                        )
                      : CustomButton(
                          label: 'CONTINUE',
                          onPressed: () {
                            switch (step) {
                              case 0:
                                if (address.isNotEmpty) {
                                  step++;
                                  setState(() {});
                                } else {
                                  customToast(text: 'Add Address');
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
                                  customToast(text: 'Update Profile');
                                }
                                break;

                              case 2:
                                // context.read<OrderBloc>().add(
                                //   PlaceOrder(cart.cartProducts),
                                // );
                                // context.read<CartBloc>().add(ClearCart());
                                // Navigator.of(context).pushReplacement(
                                //   MaterialPageRoute(
                                //     builder: (context) => const HomeScreen(index: 2),
                                //   ),
                                // );

                                break;
                            }
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget payButton({
    required ProfileModel profile,
    required List<ProductModel> products,
    required double totalPrice,
  }) {
    return BlocConsumer<PaymentBloc, PaymentState>(
      listener: (context, state) {
        if (state.status == PaymentStatus.captured ||
            state.status == PaymentStatus.authorized) {
          context.read<CartBloc>().add(ClearCart());
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      },
      // buildWhen: (previous, current) =>
      //     previous.isLoading != current.isLoading,
      builder: (context, state) {
        return FilledButton.tonal(
          style: const ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(AppColors.cyanSoft),
          ),
          onPressed: state.isLoading
              ? null
              : () {
                  context.read<PaymentBloc>().add(
                    StartPayment(
                      profile: profile,
                      products: products,
                      totalPrice: totalPrice,
                    ),
                  );
                },
          child: state.isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator.adaptive(),
                )
              : Text('Pay $totalPrice'),
        );
      },
    );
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

  Future<bool> openExitDialog() async {
    return await showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: AppColors.background,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 64,
              children: [
                const Text(
                  'Are you sure to exit?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Row(
                  spacing: 16,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: CustomButton(
                        outlined: true,
                        onPressed: () {
                          Navigator.of(context).pop<bool>(false);
                        },
                        label: 'Cancel',
                        icon: Icons.arrow_back_ios_new,
                      ),
                    ),
                    Expanded(
                      child: CustomButton(
                        onPressed: () async {
                          Navigator.of(context).pop<bool>(true);
                        },
                        label: 'Exit',
                        icon: Icons.restart_alt,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
