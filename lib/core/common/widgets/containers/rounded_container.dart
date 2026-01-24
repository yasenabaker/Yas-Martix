import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

class RoundedContainer extends StatelessWidget {
  final double? height;
  final double? width;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool showBorder;
  final Color borderColor;
  final Color backgroundColor;
  final Widget? child;

  const RoundedContainer({
    super.key,
    this.height,
    this.width,
    this.padding,
    this.margin,
    this.child,
    this.showBorder = false,
    this.radius = YSizes.cardRadiusLg,
    this.borderColor = YAppColors.borderPrimary,
    this.backgroundColor = YAppColors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: backgroundColor,
        border: showBorder ? Border.all(color: borderColor) : null,
      ),
      child: child,
    );
  }
}
