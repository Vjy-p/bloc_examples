import 'package:bloc_examples/auth/bloc/auth_cubit.dart';
import 'package:bloc_examples/auth/bloc/auth_state.dart';
import 'package:bloc_examples/auth/views/screens/app_lock_gate_screen.dart';
import 'package:bloc_examples/auth/views/screens/login_screen.dart';
import 'package:bloc_examples/auth/views/screens/sign_up_screen.dart';
import 'package:bloc_examples/chat_bot/bloc/chat_bot_bloc.dart';
import 'package:bloc_examples/core/config/api_config.dart';
import 'package:bloc_examples/home_screen.dart';
import 'package:bloc_examples/notifications/bloc/notifications_bloc.dart';
import 'package:bloc_examples/orders/bloc/order_bloc.dart';
import 'package:bloc_examples/orders/bloc/order_event.dart';
import 'package:bloc_examples/payments/bloc/payment_bloc.dart';
import 'package:bloc_examples/profile/bloc/profile_bloc.dart';
import 'package:bloc_examples/utils/custom_loading.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'address/bloc/address_bloc.dart';
import 'cart/bloc/cart_bloc.dart';
import 'chat/bloc/chat_bloc.dart';
import 'products/bloc/product_event.dart';
import 'products/bloc/products_bloc.dart';
import 'utils/theme/app_theme.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const MyApp());
  configLoading();
}

Future configLoading() async {
  EasyLoading.instance
    ..displayDuration = const Duration(milliseconds: 2000)
    ..indicatorType = EasyLoadingIndicatorType.fadingCircle
    ..loadingStyle = EasyLoadingStyle.dark
    ..indicatorSize = 45.0
    ..radius = 10.0
    ..maskType = EasyLoadingMaskType
        .black // Dim the background
    ..userInteractions = false
    ..dismissOnTap = false;
  // PaymentRepository.instance.database;
  // PaymentRepository.instance.deleteAllPayments();

  await sb.Supabase.initialize(
    url: ApiConfig.supabaseUrl,
    publishableKey: ApiConfig.supabaseKey,
  );
}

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
      BlocProvider(create: (_) => AuthCubit()),
      BlocProvider(create: (_) => PaymentBloc()),
      // BlocProvider(create: (_) => FeedBloc()),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEON_CORE',
      theme: AppTheme.dark,
      home: const SplashScreen(),
      builder: EasyLoading.init(),
      navigatorKey: navigatorKey,
    ),
  );
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLockGate(
      lockAfter: const Duration(seconds: 0),
      onAccountLogin: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
      },
      child: AuroraScaffold(
        showAppBar: false,
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.loading) {
              customLoading();
            } else if (state.authenticated && state.user != null) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            } else if (state.user != null) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            } else if (!state.authenticated && state.user == null) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const SignUpScreen()),
              );
            } else {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            }
          },
          builder: (context, state) {
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
