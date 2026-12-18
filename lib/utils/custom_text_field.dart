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

class CustomTextField extends StatefulWidget {
  const CustomTextField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    required this.currentFocus,
    this.nextFocus,
    this.borderColor,
    this.borderRadius,
    this.textColor,
    this.keyboardType,
    this.enable = true,
    this.inputAction,
    this.isEmail = false,
    this.isPinCode = false,
    this.isMobileNumber = false,
    this.isPassword = false,
    this.maxLines,
    this.maxCount,
    this.validate = true,
    this.onChanged,
    this.onFieldSubmitted,
  });

  final String label;
  final Icon icon;
  final TextEditingController controller;
  final FocusNode currentFocus;
  final FocusNode? nextFocus;
  final Color? borderColor;
  final double? borderRadius;
  final Color? textColor;
  final TextInputType? keyboardType;
  final bool enable;
  final TextInputAction? inputAction;
  final bool isEmail;
  final bool isPinCode;
  final bool isMobileNumber;
  final bool isPassword;
  final int? maxLines;
  final int? maxCount;
  final bool validate;
  final Function(String)? onChanged;
  final Function(String)? onFieldSubmitted;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool showObscur = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: widget.isPinCode || widget.isMobileNumber
          ? const TextInputType.numberWithOptions()
          : widget.keyboardType ?? TextInputType.text,
      style: customTextStyle(color: widget.textColor ?? AppColors.muted),
      controller: widget.controller,
      focusNode: widget.currentFocus,
      maxLines: widget.isPassword
          ? 1
          : widget.isPinCode || widget.isMobileNumber
          ? 1
          : widget.maxLines,
      obscureText: widget.isPassword ? showObscur : false,
      maxLength: widget.isPinCode
          ? 6
          : widget.isMobileNumber
          ? 10
          : widget.maxCount,

      textCapitalization: TextCapitalization.words,
      textInputAction:
          widget.inputAction ??
          (widget.nextFocus != null
              ? TextInputAction.next
              : TextInputAction.done),
      inputFormatters: widget.isPinCode || widget.isMobileNumber
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      decoration: InputDecoration(
        enabled: widget.enable,
        isDense: true,
        counterText: '',
        visualDensity: VisualDensity.comfortable,
        labelText: widget.label,
        prefixIcon: widget.icon,
        suffixIcon: widget.isPassword
            ? showObscur
                  ? IconButton(
                      onPressed: () {
                        showObscur = !showObscur;
                        setState(() {});
                      },
                      icon: const Icon(Icons.visibility),
                    )
                  : IconButton(
                      onPressed: () {
                        showObscur = !showObscur;
                        setState(() {});
                      },
                      icon: const Icon(Icons.visibility_off),
                    )
            : null,
        labelStyle: customTextStyle(color: widget.textColor ?? AppColors.muted),
        hintStyle: customTextStyle(color: widget.textColor ?? AppColors.muted),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: widget.borderColor ?? AppColors.muted),
          borderRadius: BorderRadius.circular(widget.borderRadius ?? 10),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.borderColor ?? AppColors.muted),
          borderRadius: BorderRadius.circular(widget.borderRadius ?? 10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.borderColor ?? AppColors.muted),
          borderRadius: BorderRadius.circular(widget.borderRadius ?? 10),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.borderColor ?? AppColors.muted),
          borderRadius: BorderRadius.circular(widget.borderRadius ?? 10),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: widget.borderColor ?? AppColors.muted),
          borderRadius: BorderRadius.circular(widget.borderRadius ?? 10),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.danger),
          borderRadius: BorderRadius.circular(widget.borderRadius ?? 10),
        ),
        filled: true,
        fillColor: AppColors.surface.withValues(alpha: 0.5),
      ),
      onChanged: widget.onChanged,
      onFieldSubmitted:
          widget.onFieldSubmitted ??
          (value) {
            fieldFocusChange(
              context: context,
              currentFocus: widget.currentFocus,
              nextFocus: widget.nextFocus,
            );
          },
      onTapOutside: (event) {
        if (FocusManager.instance.primaryFocus!.hasFocus) {
          widget.currentFocus.unfocus();
        }
      },
      validator: widget.validate
          ? (value) {
              if (widget.isPassword) {
                return _validatePassword(value);
              } else if (value == null || value.isEmpty) {
                return widget.label.toLowerCase().contains('Enter')
                    ? 'Enter ${widget.label.substring(5).toLowerCase()}'
                    : 'Enter ${widget.label.toLowerCase()}';
                // } else if (isEmail) {
                //   return GetUtils.isEmail(value.toString())
                //       ? null
                //       : "Enter Correct E-mail";
              } else if (widget.isEmail &&
                  !RegExp(
                    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                  ).hasMatch(value)) {
                return 'Enter a valid email address';
              } else if (widget.isPinCode && value.length < 6) {
                return 'Enter correct pin code';
              } else if (widget.isMobileNumber && value.length < 10) {
                return 'Enter correct mobile number';
              } else {
                return null;
              }
            }
          : null,
    );
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters long';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=~`\[\];\/\\]').hasMatch(value)) {
      return 'Password must contain at least one symbol';
    }
    return null; // valid
  }
}
