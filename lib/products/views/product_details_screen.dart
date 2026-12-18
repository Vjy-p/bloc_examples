import 'package:bloc_examples/cart/bloc/cart_bloc.dart';
import 'package:bloc_examples/cart/bloc/cart_event.dart';
import 'package:bloc_examples/cart/bloc/cart_state.dart';
import 'package:bloc_examples/cart/views/cart_screen.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_bloc.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_event.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../products/models/product_model.dart';
import '../../../utils/widgets/aurora_scaffold.dart';

class ProductDetailsScreen extends StatelessWidget {
  final ProductModel product;
  const ProductDetailsScreen({super.key, required this.product});
  @override
  Widget build(BuildContext context) {
    final image =
        product.thumbnail ??
        (product.images.isNotEmpty ? product.images.first : '');
    return AuroraScaffold(
      title: 'Product Details',
      actions: [
        BlocBuilder<WishlistBloc, WishlistState>(
          builder: (_, state) {
            bool saved = state.savedIds.contains(product.id);
            return InkWell(
              onTap: () {
                context.read<WishlistBloc>().add(ToggleSaved(product));
              },
              child: Container(
                width: 28,
                height: 28,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: .72),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24),
                ),
                child: Icon(
                  saved ? Icons.favorite : Icons.favorite_border,
                  color: saved ? AppColors.pink : AppColors.text,
                  size: 16,
                ),
              ),
            );
          },
        ),
      ],
      bottomNavigationBar: bottomBarWidget(context: context),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: image.isEmpty
                      ? const ColoredBox(color: AppColors.surface2)
                      : Image.network(image, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              product.brand ?? 'NEON LABS',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: AppColors.cyan),
            ),
            const SizedBox(height: 8),
            Text(
              product.title ?? '',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: AppColors.warning,
                  size: 20,
                ),
                const SizedBox(width: 5),
                Text(
                  '${product.rating ?? 0}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(width: 14),
                Text(
                  '${product.reviews.length} reviews',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              '\$${(product.price ?? 0).toStringAsFixed(2)}',
              style: Theme.of(
                context,
              ).textTheme.displayLarge?.copyWith(color: AppColors.cyan),
            ),
            const SizedBox(height: 22),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DESCRIPTION',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product.description ??
                        'Precision-engineered product with premium materials and a refined user experience.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.local_shipping_outlined,
                      color: AppColors.cyan,
                    ),
                    title: const Text('Fast delivery'),
                    subtitle: Text(
                      product.shippingInformation ??
                          'Free delivery on eligible orders',
                    ),
                  ),
                  ListTile(
                    tileColor: Colors.transparent,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.autorenew,
                      color: AppColors.violet,
                    ),
                    title: const Text('Easy returns'),
                    subtitle: Text(
                      product.returnPolicy ?? '30-day return policy',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }

  Widget bottomBarWidget({required BuildContext context}) {
    return BottomAppBar(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: BlocBuilder<CartBloc, CartState>(
        builder: (_, state) {
          ProductModel? cartItem;
          try {
            cartItem = state.cartProducts.firstWhere((e) => e.id == product.id);
          } catch (_) {
            cartItem = null;
          }

          return cartItem != null
              ? GlassCard(
                  padding: EdgeInsetsGeometry.zero,
                  child: Row(
                    spacing: 16,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        style: const ButtonStyle(
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          padding: WidgetStatePropertyAll(EdgeInsets.zero),
                        ),
                        onPressed: state.status == CartStatus.loading
                            ? null
                            : () => context.read<CartBloc>().add(
                                UpdateProduct(
                                  product.id ?? 0,
                                  product,
                                  cartItem!.quantity - 1,
                                ),
                              ),
                        icon: const Icon(Icons.remove_circle_outline, size: 20),
                      ),
                      // state.status == CartStatus.loading
                      //     ? const Center(
                      //         child: CircularProgressIndicator.adaptive(),
                      //       )
                      //     :
                      Text(
                        cartItem.quantity <= 0 ? '1' : '${cartItem.quantity}',
                      ),
                      IconButton(
                        style: const ButtonStyle(
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          padding: WidgetStatePropertyAll(EdgeInsets.zero),
                        ),
                        onPressed: state.status == CartStatus.loading
                            ? null
                            : () => context.read<CartBloc>().add(
                                UpdateProduct(
                                  product.id ?? 0,
                                  product,
                                  cartItem!.quantity + 1,
                                ),
                              ),
                        icon: const Icon(Icons.add_circle_outline, size: 20),
                      ),
                    ],
                  ),
                )
              : state.status == CartStatus.loading
              ? const Center(child: CircularProgressIndicator.adaptive())
              : Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        label: 'ADD TO CART',
                        icon: Icons.shopping_bag_outlined,
                        onPressed: () {
                          context.read<CartBloc>().add(
                            UpdateProduct(product.id ?? 0, product, 1),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GlassCard(
                        padding: EdgeInsetsGeometry.zero,
                        child: CustomButton(
                          label: 'BUY NOW',
                          outlined: true,
                          onPressed: () {
                            context.read<CartBloc>().add(
                              UpdateProduct(product.id ?? 0, product, 1),
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CartScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
        },
      ),
    );
  }
}
