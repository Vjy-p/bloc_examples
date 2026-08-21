import 'package:bloc_examples/orders/bloc/order_bloc.dart';
import 'package:bloc_examples/orders/models/order_status.dart';
import 'package:bloc_examples/orders/views/order_details_screen.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/section_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderBloc>().state.orders;
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: SectionTitle(eyebrow: 'ACCOUNT', title: 'Orders'),
        ),
        if (orders.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('No orders yet')),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((_, i) {
                final o = orders[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => OrderDetailsScreen(order: o),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '#${o.id}',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            _Status(status: o.status),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '${o.products.length} products · \$${o.total.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 14),
                        LinearProgressIndicator(
                          value: o.status == OrderStatus.delivered
                              ? 1
                              : o.status == OrderStatus.outForDelivery
                              ? .8
                              : o.status == OrderStatus.dispatched
                              ? .5
                              : 0.1,
                          minHeight: 3,
                          color: AppColors.cyan,
                          backgroundColor: Colors.white12,
                        ),
                        const SizedBox(height: 10),
                        if (o.status != OrderStatus.delivered)
                          Text(
                            'Estimated delivery · Tomorrow',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                      ],
                    ),
                  ),
                );
              }, childCount: orders.length),
            ),
          ),
      ],
    );
  }
}

class _Status extends StatelessWidget {
  final OrderStatus status;
  const _Status({required this.status});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.cyan.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.cyan.withValues(alpha: .35)),
    ),
    child: Text(
      status.name,
      style: Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(color: AppColors.cyan),
    ),
  );
}
