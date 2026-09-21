import 'package:bloc_examples/cart/bloc/cart_event.dart';
import 'package:bloc_examples/checkout/views/checkout_screen.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../cart/bloc/cart_bloc.dart';
import '../../../cart/bloc/cart_state.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return AuroraScaffold(
      isSecondary: true,
      title: 'SHOPPING CART',
      child: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          final items = state.cartProducts;
          final total = state.totalPrice;
          return CustomScrollView(
            slivers: [
              if (items.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('Your cart is empty')),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((_, i) {
                      final p = items[i];
                      final image =
                          p.thumbnail ??
                          (p.images.isNotEmpty ? p.images.first : '');
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GlassCard(
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: SizedBox(
                                    child: image.isEmpty
                                        ? const ColoredBox(
                                            color: AppColors.surface2,
                                          )
                                        : Image.network(
                                            image,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                flex: 5,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.title ?? '',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 7),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          '\$${(p.price ?? 0).toStringAsFixed(2)}',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            color: AppColors.surface2
                                                .withValues(alpha: 0.7),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 1,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              IconButton(
                                                style: const ButtonStyle(
                                                  tapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  fixedSize:
                                                      WidgetStatePropertyAll(
                                                        Size(20, 20),
                                                      ),
                                                ),
                                                onPressed: () => context
                                                    .read<CartBloc>()
                                                    .add(
                                                      UpdateProduct(
                                                        p.id ?? 0,
                                                        p,
                                                        p.quantity - 1,
                                                      ),
                                                    ),
                                                icon: const Icon(
                                                  Icons.remove_circle_outline,
                                                  size: 18,
                                                  color: AppColors.muted,
                                                ),
                                              ),
                                              Text(
                                                '${p.quantity}',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: AppColors.muted,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              IconButton(
                                                style: const ButtonStyle(
                                                  tapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  fixedSize:
                                                      WidgetStatePropertyAll(
                                                        Size(20, 20),
                                                      ),
                                                ),
                                                onPressed: () => context
                                                    .read<CartBloc>()
                                                    .add(
                                                      UpdateProduct(
                                                        p.id ?? 0,
                                                        p,
                                                        p.quantity + 1,
                                                      ),
                                                    ),
                                                icon: const Icon(
                                                  Icons.add_circle_outline,
                                                  size: 18,
                                                  color: AppColors.muted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }, childCount: items.length),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                  child: GlassCard(
                    child: Column(
                      children: [
                        const _Row(label: 'SUBTOTAL', valueLabel: null),
                        _Row(
                          label: 'ITEMS',
                          valueLabel:
                              '${items.fold<int>(0, (s, p) => s + p.quantity)}',
                        ),
                        _Row(
                          label: 'TOTAL',
                          valueLabel: '\$${total.toStringAsFixed(2)}',
                          strong: true,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            label: 'PROCEED TO CHECKOUT',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CheckoutScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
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

class _Row extends StatelessWidget {
  final String label;
  final String? valueLabel;
  final bool strong;
  const _Row({
    required this.label,
    required this.valueLabel,
    this.strong = false,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const Spacer(),
        if (valueLabel != null)
          Text(
            valueLabel!,
            style: strong
                ? Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: AppColors.cyan)
                : Theme.of(context).textTheme.bodyLarge,
          ),
      ],
    ),
  );
}
