import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

class RememberMeAndForgotPassword extends StatelessWidget {
  final bool rememberMe;
  final ValueChanged<bool> onRememberMeChanged;

  const RememberMeAndForgotPassword({
    super.key,
    required this.rememberMe,
    required this.onRememberMeChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Full width so the two ends stay apart; on narrow screens the
    // Wrap moves "Forgot Password?" to its own line instead of overflowing.
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          /// Remember Me
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: rememberMe,
                  onChanged: (value) => onRememberMeChanged(value ?? false),
                ),
              ),
              const SizedBox(width: YSizes.spaceBtwItems),
              const Text(YTexts.rememberMe),
            ],
          ),

          /// Forgot Password
          TextButton(
            onPressed: () => YHelperFunctions.navigateToScreen(
              context,
              AppRoutes.forgetPassword,
            ),
            child: const Text(YTexts.forgetPassword),
          ),
        ],
      ),
    );
  }
}
