import 'dart:developer';

import 'package:bloc_examples/address/bloc/address_bloc.dart';
import 'package:bloc_examples/address/bloc/address_event.dart';
import 'package:bloc_examples/address/views/address_screen.dart';
import 'package:bloc_examples/chat_bot/views/chat_bot_screen.dart';
import 'package:bloc_examples/discovery/views/discovery_screen.dart';
import 'package:bloc_examples/orders/bloc/order_bloc.dart';
import 'package:bloc_examples/orders/bloc/order_event.dart';
import 'package:bloc_examples/orders/views/orders_screen.dart';
import 'package:bloc_examples/products/bloc/products_bloc.dart';
import 'package:bloc_examples/products/models/product_model.dart';
import 'package:bloc_examples/profile/bloc/profile_bloc.dart';
import 'package:bloc_examples/profile/bloc/profile_event.dart';
import 'package:bloc_examples/profile/views/profile_screen.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_bloc.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'categories/views/categories_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.index = 0});
  final int index;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;

  List<ProductModel> get products {
    final remote = context.watch<ProductsBloc>().state.products;
    return remote.isNotEmpty ? remote : [];
  }

  @override
  void initState() {
    index = widget.index;
    super.initState();
    context.read<AddressBloc>().add(FetchAddress());
    context.read<OrderBloc>().add(const LoadOrders());
    context.read<ProfileBloc>().add(FetchProfile());
    context.read<WishlistBloc>().add(const LoadWhishlistIds());
  }

  @override
  Widget build(BuildContext context) => AuroraScaffold(
    showAppBar: false,
    bottomNavigationBar: bottomBar,
    floatingActionButton: index == 3
        ? null
        : FloatingActionButton(
            onPressed: _openChat,
            backgroundColor: AppColors.cyan.withValues(alpha: 0.5),
            foregroundColor: AppColors.background,
            child: const Icon(Icons.support_agent, color: AppColors.muted),
          ),

    child: IndexedStack(
      index: index,
      children: [
        DiscoveryScreen(
          onViewAllCategories: () {
            index = 1;
            setState(() {});
            log('index $index');
          },
        ),
        const CategoriesScreen(),
        const OrdersScreen(),
        ProfileScreen(
          onAddresses: _addresses,
          onSupport: _openChat,
          onOrders: () {
            index = 2;
            setState(() {});
          },
        ),
      ],
    ),
  );
  Widget get bottomBar => NavigationBar(
    selectedIndex: index,
    onDestinationSelected: (i) => setState(() => index = i),
    backgroundColor: AppColors.surface.withValues(alpha: .96),
    indicatorColor: AppColors.cyan.withValues(alpha: .12),
    destinations: const [
      NavigationDestination(
        icon: Icon(Icons.explore_outlined),
        selectedIcon: Icon(Icons.explore),
        label: 'Explore',
      ),
      NavigationDestination(
        icon: Icon(Icons.grid_view_outlined),
        selectedIcon: Icon(Icons.grid_view),
        label: 'Categories',
      ),

      NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: 'Orders',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'Profile',
      ),
    ],
  );

  void _openChat() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const ChatBotScreen()),
  );
  void _addresses() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AddressScreen()),
  );
}
