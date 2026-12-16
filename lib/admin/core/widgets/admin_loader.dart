import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// The delivery animation with a caption, as in the course
/// ("Logging you in...", "Loading your data...").
class AdminLoader extends StatelessWidget {
  final String text;

  const AdminLoader({super.key, this.text = "Loading your data..."});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 180,
            height: 180,
            child: Lottie.asset(YImageStrings.onboardingImage3),
          ),
          const SizedBox(height: YSizes.sm),
          Text(text, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
