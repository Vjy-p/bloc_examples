import 'package:bloc_examples/cart/views/cart_screen.dart';
import 'package:bloc_examples/categories/views/category_screen.dart';
import 'package:bloc_examples/discovery/views/search_screen.dart';
import 'package:bloc_examples/notifications/views/notifications_screen.dart';
import 'package:bloc_examples/products/bloc/product_event.dart';
import 'package:bloc_examples/products/bloc/product_state.dart';
import 'package:bloc_examples/products/bloc/products_bloc.dart';
import 'package:bloc_examples/products/views/product_card.dart';
import 'package:bloc_examples/products/views/product_details_screen.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_text.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/section_tile.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_bloc.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_event.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cart/bloc/cart_bloc.dart';
import '../../cart/bloc/cart_event.dart';
import '../../products/models/product_model.dart';

class DiscoveryScreen extends StatefulWidget {
  final VoidCallback onViewAllCategories;
  const DiscoveryScreen({super.key, required this.onViewAllCategories});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  List<ProductModel> get products {
    final remote = context.watch<ProductsBloc>().state.products;
    return remote.isNotEmpty ? remote : [];
  }

  bool get error {
    final remote = context.watch<ProductsBloc>().state.status;
    return remote == ProductStatus.failure;
  }

  bool get isLoading {
    final remote = context.watch<ProductsBloc>().state.status;
    return remote == ProductStatus.categoryLoading;
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEON_CORE',
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: AppColors.cyan),
                    ),
                    Text(
                      'DISCOVERY HUB',
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  style: ButtonStyle(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    padding: WidgetStatePropertyAll(EdgeInsets.zero),
                  ),
                  onPressed: () {
                    Navigator.of(
                      context,
                    ).push(MaterialPageRoute(builder: (_) => CartScreen()));
                  },
                  icon: const Icon(
                    Icons.shopping_basket_rounded,
                    color: AppColors.muted,
                  ),
                ),
                IconButton(
                  style: ButtonStyle(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    padding: WidgetStatePropertyAll(EdgeInsets.zero),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => NotificationsScreen()),
                    );
                  },
                  icon: Icon(Icons.notifications, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: TextFormField(
              readOnly: true,
              decoration: const InputDecoration(
                isDense: true,
                prefixIcon: Icon(Icons.search),
                hintText: 'Search products, brands and categories',
              ),
              onTap: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (context) => SearchScreen()));
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: GlassCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AURORA DROP 04',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: AppColors.cyan),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Technology that\nfeels alive.',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Limited release · up to 35% off',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.auto_awesome,
                    size: 62,
                    color: AppColors.violet,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isLoading)
          SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 100),
                child: CircularProgressIndicator(),
              ),
            ),
          )
        else if (error)
          SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(60),
                child: Column(
                  spacing: 20,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomText(
                      text: "Something went wrong!",
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: AppColors.text,
                    ),
                    CustomButton(
                      label: "Retry",
                      onPressed: () {
                        context.read<ProductsBloc>().add(FetchCategories());
                      },
                    ),
                  ],
                ),
              ),
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: SectionTitle(
              eyebrow: 'EXPLORE',
              title: 'Neural categories',
              onSeeAll: () => widget.onViewAllCategories,
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: BlocBuilder<ProductsBloc, ProductState>(
                builder: (context, state) {
                  if (state.status == ProductStatus.failure) {
                    return Center(
                      child: Column(
                        spacing: 20,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomText(
                            text: "Something went wrong!",
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: AppColors.text,
                          ),
                          CustomButton(
                            label: "Retry",
                            onPressed: () {
                              context.read<ProductsBloc>().add(
                                FetchCategories(),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  }

                  if (state.status == ProductStatus.categoryLoading) {
                    return Center(child: CircularProgressIndicator());
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: state.categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      return InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  CategoryScreen(category: state.categories[i]),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .045),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Text(state.categories[i].name ?? ""),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SectionTitle(eyebrow: 'CURATED', title: 'Featured products'),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((_, i) {
                final p = products[i % products.length];
                return BlocBuilder<WishlistBloc, WishlistState>(
                  builder: (_, state) => ProductCard(
                    product: p,
                    saved: state.savedIds.contains(p.id),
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
                  ),
                );
              }, childCount: products.isEmpty ? 0 : 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: .64,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
