import 'package:bloc_examples/products/views/product_card.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_bloc.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_event.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../cart/bloc/cart_bloc.dart';
import '../../../cart/bloc/cart_event.dart';
import '../../../products/models/product_model.dart';

class ProductsScreen extends StatelessWidget {
  final String category;
  final List<ProductModel> products;
  final void Function(ProductModel) onProduct;
  const ProductsScreen({
    super.key,
    required this.category,
    required this.products,
    required this.onProduct,
  });
  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  category.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              IconButton(onPressed: () {}, icon: const Icon(Icons.tune)),
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            children: [
              Text(
                '${products.length} products',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.sort),
                label: const Text('SORT'),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate((_, i) {
            final p = products[i];
            return BlocBuilder<WishlistBloc, WishlistState>(
              builder: (_, state) => ProductCard(
                product: p,
                saved: state.savedIds.contains(p.id),
                onTap: () => onProduct(p),
                onSave: () => context.read<WishlistBloc>().add(ToggleSaved(p)),
                onAdd: () => context.read<CartBloc>().add(
                  UpdateProduct(p.id ?? 0, p, 1),
                ),
              ),
            );
          }, childCount: products.length),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: .64,
          ),
        ),
      ),
    ],
  );
}
