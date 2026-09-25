import 'package:bloc_examples/cart/bloc/cart_bloc.dart';
import 'package:bloc_examples/cart/bloc/cart_event.dart';
import 'package:bloc_examples/cart/bloc/cart_state.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../products/models/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback onSave;
  final bool saved;
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onSave,
    required this.saved,
  });
  @override
  Widget build(BuildContext context) {
    final image =
        product.thumbnail ??
        (product.images.isNotEmpty ? product.images.first : '');
    return GlassCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                    child: AspectRatio(
                      aspectRatio: .9,
                      child: image.isEmpty
                          ? const ColoredBox(color: AppColors.surface2)
                          : CachedNetworkImage(
                              imageUrl: image,
                              fit: BoxFit.contain,
                              errorWidget: (_, _, _) => const ColoredBox(
                                color: AppColors.surface2,
                                child: Icon(Icons.image_not_supported_outlined),
                              ),
                            ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: InkWell(
                    onTap: onSave,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: .72),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Icon(
                        saved ? Icons.favorite : Icons.favorite_border,
                        color: saved ? AppColors.pink : AppColors.text,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.brand ?? 'NEON LABS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: AppColors.cyan),
                ),
                const SizedBox(height: 7),
                Text(
                  product.title ?? 'Untitled product',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 30,
                  child: Row(
                    children: [
                      Text(
                        '\$${(product.price ?? 0).toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      BlocBuilder<CartBloc, CartState>(
                        builder: (_, state) {
                          ProductModel? cartItem;
                          try {
                            cartItem = state.cartProducts.firstWhere(
                              (e) => e.id == product.id,
                            );
                          } catch (_) {
                            cartItem = null;
                          }
                          return state.status == CartStatus.loading
                              ? const Center(
                                  child: CircularProgressIndicator.adaptive(),
                                )
                              : cartItem != null
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.cyan.withValues(
                                      alpha: .12,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.cyan.withValues(
                                        alpha: .4,
                                      ),
                                    ),
                                  ),
                                  alignment: Alignment.centerRight,
                                  child: Row(
                                    spacing: 2,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        style: const ButtonStyle(
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        onPressed: () =>
                                            context.read<CartBloc>().add(
                                              UpdateProduct(
                                                product.id ?? 0,
                                                product,
                                                cartItem!.quantity - 1,
                                              ),
                                            ),
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                          size: 20,
                                          // color: AppColors.danger,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                      Text(
                                        cartItem.quantity <= 0
                                            ? '1'
                                            : '${cartItem.quantity}',
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        style: const ButtonStyle(
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        onPressed: () =>
                                            context.read<CartBloc>().add(
                                              UpdateProduct(
                                                product.id ?? 0,
                                                product,
                                                cartItem!.quantity + 1,
                                              ),
                                            ),
                                        icon: const Icon(
                                          Icons.add_circle_outline,
                                          size: 20,
                                          // color: AppColors.success,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : InkWell(
                                  onTap: () {
                                    context.read<CartBloc>().add(
                                      UpdateProduct(
                                        product.id ?? 0,
                                        product,
                                        1,
                                      ),
                                    );
                                  },
                                  child: Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColors.cyan.withValues(
                                        alpha: .12,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.cyan.withValues(
                                          alpha: .4,
                                        ),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.add,
                                      color: AppColors.cyan,
                                      size: 20,
                                    ),
                                  ),
                                );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
