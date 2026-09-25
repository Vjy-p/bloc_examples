import 'package:bloc_examples/checkout/views/section_tile.dart';
import 'package:flutter/material.dart';

class CheckoutReviewTile extends StatelessWidget {
  const CheckoutReviewTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const SectionTile(
      title: 'REVIEW',
      icon: Icons.verified_outlined,
      text: 'Everything looks good. Ready to place your order.',
    );
  }
}
