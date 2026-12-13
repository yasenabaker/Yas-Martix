import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

/// Image, title, optional email, sub-title and buttons, centred.
/// Shared by the success, verify-email and reset-password screens.
class StatusPageLayout extends StatelessWidget {
  /// A Lottie `.json` animation or an image asset.
  final String image;
  final String title, subTitle;

  /// Shown under the title, e.g. the address the email was sent to.
  final String? email;

  /// Buttons under the text, spaced evenly.
  final List<Widget> actions;

  const StatusPageLayout({
    super.key,
    required this.image,
    required this.title,
    required this.subTitle,
    this.email,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = YHelperFunctions.screenWidth(context) * 0.6;

    return Column(
      children: [
        /// Image
        image.endsWith(".json")
            ? Lottie.asset(image, width: width, fit: BoxFit.contain)
            : Image(image: AssetImage(image), width: width),
        const SizedBox(height: YSizes.spaceBtwSections),

        /// Title, email & sub-title
        Text(
          title,
          style: textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: YSizes.spaceBtwItems),
        if (email != null) ...[
          Text(email!, style: textTheme.labelLarge),
          const SizedBox(height: YSizes.spaceBtwItems),
        ],
        Text(
          subTitle,
          style: textTheme.labelLarge!.copyWith(
            color: YAppColors.darkGrey,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: YSizes.spaceBtwSections),

        /// Buttons
        for (final (index, action) in actions.indexed) ...[
          if (index > 0) const SizedBox(height: YSizes.spaceBtwItems),
          action,
        ],
      ],
    );
  }
}
