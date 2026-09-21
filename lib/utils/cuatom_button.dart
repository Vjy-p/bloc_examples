import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;
  final FontStyle? fontStyle;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? textColor;
  final Color? buttonColor;

  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.outlined = false,
    this.fontStyle,
    this.fontSize,
    this.fontWeight,
    this.textColor,
    this.buttonColor,
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 17), const SizedBox(width: 8)],
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: fontSize,
            fontStyle: fontStyle,
            fontWeight: fontWeight,
          ),
        ),
      ],
    );
    return SizedBox(
      // height: 22,
      child: outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: buttonColor ?? AppColors.cyan,
                side: BorderSide(color: buttonColor ?? AppColors.cyan),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: child,
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [buttonColor ?? AppColors.cyan, AppColors.violet],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cyan.withValues(alpha: .18),
                    blurRadius: 22,
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: child,
              ),
            ),
    );
  }
}
