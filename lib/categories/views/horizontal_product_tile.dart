import 'package:bloc_examples/cart/bloc/cart_bloc.dart';
import 'package:bloc_examples/cart/bloc/cart_event.dart';
import 'package:bloc_examples/cart/bloc/cart_state.dart';
import 'package:bloc_examples/products/models/product_model.dart';
import 'package:bloc_examples/products/views/product_details_screen.dart';
import 'package:bloc_examples/utils/custom_text.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_bloc.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_event.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_state.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class HorizontalProductTile extends StatelessWidget {
  const HorizontalProductTile({super.key, required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MaterialButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ProductDetailsScreen(product: product),
            ),
          );
        },
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        // padding: const EdgeInsets.fromLTRB(2.0, 12, 10, 8),
        padding: EdgeInsets.zero,
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: GlassCard(
          padding: const EdgeInsets.fromLTRB(2, 12, 12, 12),
          child: Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                // child: CarouselView.builder(
                //   itemExtent: 200,
                //   itemBuilder: (context, index) {
                //     return CachedNetworkImage(
                //       imageUrl: product.images[index],
                //     );
                //   },
                // ),
                child: Stack(
                  children: [
                    Container(
                      alignment: Alignment.center,
                      child: CachedNetworkImage(
                        imageUrl: product.thumbnail ?? "",
                        progressIndicatorBuilder: (context, url, progress) {
                          // debugPrint("image url $url");
                          return const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorWidget: (context, url, error) {
                          // debugPrint("image url error $url\n$error");
                          return const Icon(Icons.error);
                        },
                      ),
                    ),
                    BlocBuilder<WishlistBloc, WishlistState>(
                      builder: (_, state) {
                        bool saved = state.savedIds.contains(product.id);
                        return Positioned(
                          top: 0,
                          left: 10,
                          child: InkWell(
                            onTap: () {
                              context.read<WishlistBloc>().add(
                                ToggleSaved(product),
                              );
                            },
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.background.withValues(
                                  alpha: .72,
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Icon(
                                saved ? Icons.favorite : Icons.favorite_border,
                                color: saved ? AppColors.pink : AppColors.text,
                                size: 16,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 8,
                child: Column(
                  spacing: 4,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    customText(
                      text: product.title ?? "",
                      maxLines: 2,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    customText(
                      text: product.brand ?? "",
                      maxLines: 1,
                      color: AppColors.text.withValues(alpha: 0.9),
                    ),
                    Row(
                      spacing: 8,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        customText(
                          text:
                              "${product.discountPercentage?.toString() ?? ""}%",
                          maxLines: 1,
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.italic,
                          color: AppColors.text,
                        ),
                        customText(
                          text: product.price?.toString() ?? "",
                          maxLines: 1,
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.italic,
                          color: AppColors.text,
                        ),
                      ],
                    ),
                    Row(
                      spacing: 10,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        RatingBarIndicator(
                          rating: product.rating ?? 0,
                          itemSize: 16,
                          itemBuilder: (context, _) => Icon(
                            Icons.star_rounded,
                            color: AppColors.warning.withValues(alpha: 0.7),
                          ),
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
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.cyan.withValues(
                                          alpha: .4,
                                        ),
                                      ),
                                    ),
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      spacing: 10,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                          iconSize: 18,
                                          style: const ButtonStyle(
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                            minimumSize: WidgetStatePropertyAll(
                                              Size(22, 22),
                                            ),
                                            maximumSize: WidgetStatePropertyAll(
                                              Size(24, 24),
                                            ),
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
                                          iconSize: 18,
                                          style: const ButtonStyle(
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                            minimumSize: WidgetStatePropertyAll(
                                              Size(22, 22),
                                            ),
                                            maximumSize: WidgetStatePropertyAll(
                                              Size(24, 24),
                                            ),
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
                                      width: 24,
                                      height: 24,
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
                                        size: 18,
                                      ),
                                    ),
                                  );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
