import 'package:bloc_examples/privacy_policy/model/privay_policy_model.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:flutter/material.dart';

class PrivacyTile extends StatelessWidget {
  final PrivayPolicyModel rule;
  const PrivacyTile({super.key, required this.rule});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${rule.id}. ${rule.title}",
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            rule.description,
            style: const TextStyle(height: 1.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
