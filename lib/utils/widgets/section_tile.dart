import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:flutter/material.dart';

class SectionTitle extends StatelessWidget {
  final String eyebrow;
  final String title;
  final VoidCallback? onSeeAll;
  final EdgeInsets padding;
  const SectionTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    this.onSeeAll,
    this.padding = const EdgeInsets.fromLTRB(20, 26, 20, 14),
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: AppColors.cyan),
                ),
                const SizedBox(height: 6),
                Text(title, style: Theme.of(context).textTheme.headlineMedium),
              ],
            ),
          ),
          if (onSeeAll != null)
            TextButton(onPressed: onSeeAll, child: const Text('VIEW ALL')),
        ],
      ),
    );
  }
}
