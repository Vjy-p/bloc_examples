import 'package:bloc_examples/address/bloc/address_bloc.dart';
import 'package:bloc_examples/auth/bloc/auth_cubit.dart';
import 'package:bloc_examples/auth/views/screens/login_screen.dart';
import 'package:bloc_examples/home_screen.dart';
import 'package:bloc_examples/notifications/views/notifications_screen.dart';
import 'package:bloc_examples/payments/presentation/screens/payments_screen.dart';
import 'package:bloc_examples/privacy_policy/views/privacy_policy_screen.dart';
import 'package:bloc_examples/profile/bloc/profile_bloc.dart';
import 'package:bloc_examples/profile/views/edit_profile_screen.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_bloc.dart';
import 'package:bloc_examples/wishlist/views/wishlist_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback onAddresses;
  final VoidCallback onSupport;
  final VoidCallback onOrders;
  const ProfileScreen({
    super.key,
    required this.onAddresses,
    required this.onSupport,
    required this.onOrders,
  });

  // SecuritySettings

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WishlistBloc>().state;
    final address = context.watch<AddressBloc>().state.address.length;
    final profile = context.watch<ProfileBloc>().state.profile;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: GlassCard(
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.surface2,
                    child: Icon(Icons.person_outline, color: AppColors.cyan),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      spacing: 4,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile?.name ?? '',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          profile?.mobileNumber ?? '',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        Text(
                          profile?.email ?? '',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        (MaterialPageRoute(
                          builder: (_) => const EditProfileScreen(),
                        )),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          sliver: SliverGrid(
            delegate: SliverChildListDelegate([
              _Tile(
                icon: Icons.receipt_long_outlined,
                title: 'ORDERS',
                value: '${state.savedIds.length}',
                onTap: () {
                  Navigator.of(context).pushReplacement(
                    (MaterialPageRoute(
                      builder: (_) => const HomeScreen(index: 2),
                    )),
                  );
                },
              ),
              _Tile(
                icon: Icons.favorite_border,
                title: 'SAVED',
                value: '${state.savedIds.length}',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WishlistScreen()),
                  );
                },
              ),
              _Tile(
                icon: Icons.location_on_outlined,
                title: 'ADDRESSES',
                value: address.toString(),
                onTap: onAddresses,
              ),
              _Tile(
                icon: Icons.support_agent,
                title: 'SUPPORT',
                value: '24/7',
                onTap: onSupport,
              ),
            ]),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.25,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            child: GlassCard(
              child: Column(
                children: [
                  // const _Setting(
                  //   icon: Icons.person_outline,
                  //   title: 'Personal information',
                  // ),
                  _Setting(
                    icon: Icons.credit_card_outlined,
                    title: 'Payments',
                    onTap: () {
                      Navigator.of(context).push(
                        (MaterialPageRoute(
                          builder: (_) => const PaymentsScreen(),
                        )),
                      );
                    },
                  ),
                  _Setting(
                    icon: Icons.notifications_none,
                    title: 'Notifications',
                    onTap: () {
                      Navigator.of(context).push(
                        (MaterialPageRoute(
                          builder: (_) => const NotificationsScreen(),
                        )),
                      );
                    },
                  ),

                  _Setting(
                    icon: Icons.shield_outlined,
                    title: 'Privacy & security',
                    onTap: () {
                      Navigator.of(context).push(
                        (MaterialPageRoute(
                          builder: (_) => const PrivacyPolicyScreen(),
                        )),
                      );
                    },
                  ),
                  _Setting(
                    onTap: () async {
                      await logoutAlertBox(context: context);
                    },
                    icon: Icons.logout,
                    title: 'Logout',
                    danger: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future logoutAlertBox({required BuildContext context}) async {
    return showAdaptiveDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.fromLTRB(16, 30, 16, 20),
            child: Column(
              spacing: 40,
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Are you sure to Logout!',
                  style: TextStyle(fontSize: 20),
                ),
                Row(
                  spacing: 20,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomButton(
                      label: 'No',
                      outlined: true,
                      buttonColor: AppColors.muted,
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                    CustomButton(
                      label: 'Yes',
                      onPressed: () async {
                        bool resp = await context.read<AuthCubit>().logout();
                        if (resp) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                          // Navigator.of(context).pop();
                        }
                      },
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

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title, value;
  final VoidCallback onTap;
  const _Tile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GlassCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.cyan),
        const Spacer(),
        Text(title, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 5),
        Text(value, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );
}

class _Setting extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool danger;
  final Function()? onTap;
  const _Setting({
    required this.icon,
    required this.title,
    this.danger = false,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    elevation: 0,
    color: Colors.transparent,
    child: ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: danger ? AppColors.danger : AppColors.muted),
      title: Text(
        title,
        style: TextStyle(color: danger ? AppColors.danger : AppColors.text),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18),
    ),
  );
}
