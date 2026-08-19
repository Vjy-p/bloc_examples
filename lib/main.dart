import 'package:bloc_examples/chat_bot/bloc/chat_bot_bloc.dart';
import 'package:bloc_examples/home_screen.dart';
import 'package:bloc_examples/notifications/bloc/notifications_bloc.dart';
import 'package:bloc_examples/orders/bloc/order_bloc.dart';
import 'package:bloc_examples/orders/bloc/order_event.dart';
import 'package:bloc_examples/profile/bloc/profile_bloc.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'address/bloc/address_bloc.dart';
import 'cart/bloc/cart_bloc.dart';
import 'chat/bloc/chat_bloc.dart';
import 'products/bloc/product_event.dart';
import 'products/bloc/products_bloc.dart';
import 'utils/theme/app_theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => ProductsBloc()..add(FetchProduct())),
      BlocProvider(create: (_) => CartBloc()),
      BlocProvider(create: (_) => OrderBloc()..add(const LoadOrders())),
      BlocProvider(create: (_) => AddressBloc()),
      BlocProvider(create: (_) => ChatBloc()),
      BlocProvider(create: (_) => ChatBotBloc()),
      BlocProvider(create: (_) => ProfileBloc()),
      BlocProvider(create: (_) => WishlistBloc()),
      BlocProvider(create: (_) => NotificationsBloc()),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEON_CORE',
      theme: AppTheme.dark,
      home: const HomeScreen(),
    ),
  );
}
