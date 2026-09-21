import 'package:bloc_examples/utils/custom_text.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void fieldFocusChange({
  required BuildContext context,
  required FocusNode currentFocus,
  FocusNode? nextFocus,
}) {
  currentFocus.unfocus();
  FocusScope.of(context).requestFocus(nextFocus);
}

Widget customTextField({
  required BuildContext context,
  required String label,
  required Icon icon,
  required TextEditingController controller,
  required FocusNode currentFocus,
  FocusNode? nextFocus,
  Color? borderColor,
  double? borderRadius,
  Color? textColor,
  TextInputType? keyboardType,
  bool enable = true,
  TextInputAction? inputAction,
  bool isEmail = false,
  bool isPinCode = false,
  bool isMobileNumber = false,
  int? maxLines,
  int? maxCount,
  bool validate = true,
  Function(String)? onChanged,
  Function(String)? onFieldSubmitted,
}) {
  return TextFormField(
    keyboardType: isPinCode || isMobileNumber
        ? const TextInputType.numberWithOptions()
        : keyboardType ?? TextInputType.text,
    style: customTextStyle(color: textColor ?? AppColors.muted),
    controller: controller,
    focusNode: currentFocus,
    maxLines: isPinCode || isMobileNumber ? 1 : maxLines,
    maxLength: isPinCode
        ? 6
        : isMobileNumber
        ? 10
        : maxCount,

    textCapitalization: TextCapitalization.words,
    textInputAction:
        inputAction ??
        (nextFocus != null ? TextInputAction.next : TextInputAction.done),
    inputFormatters: isPinCode || isMobileNumber
        ? [FilteringTextInputFormatter.digitsOnly]
        : null,
    decoration: InputDecoration(
      enabled: enable,
      isDense: true,
      counterText: "",
      visualDensity: VisualDensity.comfortable,
      labelText: label,
      prefixIcon: icon,
      labelStyle: customTextStyle(color: textColor ?? AppColors.muted),
      hintStyle: customTextStyle(color: textColor ?? AppColors.muted),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: borderColor ?? AppColors.muted),
        borderRadius: BorderRadius.circular(borderRadius ?? 10),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: borderColor ?? AppColors.muted),
        borderRadius: BorderRadius.circular(borderRadius ?? 10),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: borderColor ?? AppColors.muted),
        borderRadius: BorderRadius.circular(borderRadius ?? 10),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: borderColor ?? AppColors.muted),
        borderRadius: BorderRadius.circular(borderRadius ?? 10),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: borderColor ?? AppColors.muted),
        borderRadius: BorderRadius.circular(borderRadius ?? 10),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.danger),
        borderRadius: BorderRadius.circular(borderRadius ?? 10),
      ),
      filled: true,
      fillColor: AppColors.surface.withValues(alpha: 0.5),
    ),
    onChanged: onChanged,
    onFieldSubmitted:
        onFieldSubmitted ??
        (value) {
          fieldFocusChange(
            context: context,
            currentFocus: currentFocus,
            nextFocus: nextFocus,
          );
        },
    onTapOutside: (event) {
      if (FocusManager.instance.primaryFocus!.hasFocus) {
        currentFocus.unfocus();
      }
    },
    validator: validate
        ? (value) {
            if (value == null || value.isEmpty) {
              return label.toLowerCase().contains("Enter")
                  ? "Enter ${label.substring(5).toLowerCase()}"
                  : "Enter ${label.toLowerCase()}";
              // } else if (isEmail) {
              //   return GetUtils.isEmail(value.toString())
              //       ? null
              //       : "Enter Correct E-mail";
            } else if (isEmail &&
                !RegExp(
                  r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                ).hasMatch(value)) {
              return 'Enter a valid email address';
            } else if (isPinCode && value.length < 6) {
              return "Enter correct pin code";
            } else if (isMobileNumber && value.length < 10) {
              return "Enter correct mobile number";
            } else {
              return null;
            }
          }
        : null,
  );
}
