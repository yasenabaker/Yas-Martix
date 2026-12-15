import 'package:yas_martix/core/helpers/app_image.dart';
import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../constants/sizes.dart';
import '../../../helpers/helper_functions.dart';

class CircularImage extends StatelessWidget {
  final double width, height, padding;
  final String imageURL;
  final Color? backgroundColor;
  final Color? overlayColor;
  final BoxFit? fit;

  const CircularImage({
    super.key,
    this.width = 56,
    this.height = 56,
    this.padding = YSizes.sm,
    required this.imageURL,
    this.backgroundColor,
    this.overlayColor,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color:
            backgroundColor ??
            (isDarkMode ? YAppColors.black : YAppColors.white),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Image(
        image: AppImage.provider(imageURL),
        fit: fit,
        color: overlayColor,
      ),
    );
  }
}
