import 'package:bloc_examples/orders/bloc/order_state.dart';
import 'package:bloc_examples/orders/views/order_track.dart';
import 'package:bloc_examples/products/models/product_model.dart';
import 'package:bloc_examples/products/views/product_details_screen.dart';
import 'package:bloc_examples/utils/custom_text.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.order});
  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    return AuroraScaffold(
      title: "Details",
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        physics: BouncingScrollPhysics(),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '#${order.id}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),

                // _Status(status: order.status),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Created At : ',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(
                  DateFormat("dd-MMM-yyyy").format(order.createdAt),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${order.products.length} products · \$${order.total.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 26),
            GlassCard(
              padding: EdgeInsetsGeometry.zero,
              child: ExpansionTile(
                title: Text("Track"),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                collapsedShape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusGeometry.circular(16),
                ),
                childrenPadding: EdgeInsets.symmetric(horizontal: 10),
                children: [AnimatedOrderTracker(order: order)],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'Estimated delivery · Tomorrow',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Spacer(),
                TextButton(onPressed: () {}, child: const Text('TRACK')),
              ],
            ),

            const SizedBox(height: 20),
            productsWidget(),
          ],
        ),
      ),
    );
  }

  Widget productsWidget() {
    return GlassCard(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: order.products.length,
        physics: NeverScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          return productTile(context: context, product: order.products[index]);
        },
      ),
    );
  }

  Widget productTile({
    required BuildContext context,
    required ProductModel product,
  }) {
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
        padding: const EdgeInsets.fromLTRB(2, 12, 12, 12),
        // padding: EdgeInsets.zero,
        color: AppColors.muted.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(10),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                // child: CarouselView.builder(
                //   itemExtent: 200,
                //   itemBuilder: (context, index) {
                //     return CachedNetworkImage(
                //       imageUrl: product.images[index],
                //     );
                //   },
                // ),
                child: Container(
                  alignment: Alignment.center,
                  child: CachedNetworkImage(
                    imageUrl: product.thumbnail ?? "",
                    progressIndicatorBuilder: (context, url, progress) {
                      // debugPrint("image url $url");
                      return SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(),
                      );
                    },
                    errorWidget: (context, url, error) {
                      // debugPrint("image url error $url\n$error");
                      return Icon(Icons.error);
                    },
                  ),
                ),
              ),
              Expanded(
                flex: 8,
                child: Column(
                  spacing: 6,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    customText(
                      text: product.title ?? "",
                      maxLines: 2,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.muted,
                    ),

                    Row(
                      spacing: 8,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        customText(
                          text: product.price?.toString() ?? "",
                          maxLines: 1,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          // fontStyle: FontStyle.italic,
                          color: AppColors.text,
                        ),
                        customText(
                          text: "${product.quantity}",
                          maxLines: 1,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: AppColors.text,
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

class _Status extends StatelessWidget {
  final String status;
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
      status,
      style: Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(color: AppColors.cyan),
    ),
  );
}
