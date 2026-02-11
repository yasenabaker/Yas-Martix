import 'package:flutter/material.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../constants/app_colors.dart';
import '../../../constants/sizes.dart';

class CircularIcon extends StatelessWidget {
  final double? width, size;
  final double? height;
  final Color? iconColor;
  final IconData icon;
  final Color? backgroundColor;
  final VoidCallback? onPressed;

  const CircularIcon({
    super.key,
    this.width,
    this.height,
    this.iconColor,
    this.backgroundColor,
    this.onPressed,
    required this.icon,
    this.size = YSizes.lg,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color:
            backgroundColor ??
            (isDarkMode
                ? YAppColors.black.withAlpha(190)
                : YAppColors.white.withAlpha(190)),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: iconColor, size: size),
      ),
    );
  }
}
