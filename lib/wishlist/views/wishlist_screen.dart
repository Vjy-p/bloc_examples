import 'package:bloc_examples/products/views/product_card.dart';
import 'package:bloc_examples/products/views/product_details_screen.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:bloc_examples/utils/widgets/section_tile.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_bloc.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cart/bloc/cart_bloc.dart';
import '../../cart/bloc/cart_event.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    context.read<WishlistBloc>().add(LoadWhishlist());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final ids = context.watch<WishlistBloc>().state.savedIds;
    final saved = context.watch<WishlistBloc>().state.products;

    return AuroraScaffold(
      isSecondary: true,
      titleSpacing: 0,
      titleWidget: SectionTitle(
        padding: EdgeInsets.zero,
        eyebrow: 'ACCOUNT',
        title: 'Saved products',
      ),
      child: CustomScrollView(
        slivers: [
          if (saved.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  'No saved products yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.muted,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((_, i) {
                  final p = saved[i];
                  return ProductCard(
                    product: p,
                    saved: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailsScreen(product: p),
                        ),
                      );
                    },
                    onSave: () =>
                        context.read<WishlistBloc>().add(ToggleSaved(p)),
                    onAdd: () => context.read<CartBloc>().add(
                      UpdateProduct(p.id ?? 0, p, 1),
                    ),
                  );
                }, childCount: saved.length),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: .64,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
