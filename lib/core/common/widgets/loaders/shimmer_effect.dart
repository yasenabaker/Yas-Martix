import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

/// The course's shimmer placeholder (YShimmerEffect): a soft moving light
/// over a grey box, shown where a picture or text is still loading.
class YShimmerEffect extends StatelessWidget {
  final double? width;
  final double? height;
  final double radius;

  const YShimmerEffect({super.key, this.width, this.height, this.radius = 12});

  @override
  Widget build(BuildContext context) {
    final dark = YHelperFunctions.isDarkMode(context);
    return Shimmer.fromColors(
      baseColor: dark ? Colors.grey.shade800 : Colors.grey.shade300,
      highlightColor: dark ? Colors.grey.shade700 : Colors.grey.shade100,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: dark ? YAppColors.darkerGrey : YAppColors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
