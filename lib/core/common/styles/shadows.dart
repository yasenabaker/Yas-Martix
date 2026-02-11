import 'package:flutter/painting.dart';
import 'package:yas_martix/core/constants/app_colors.dart';

class ShadowStyle {
  
  static final verticalProductShadow = BoxShadow(
    color: YAppColors.darkGrey.withAlpha(20),
    spreadRadius: 7,
    blurRadius: 50,
    offset: const Offset(0, 2)
  );

  static final horizentalProductShadow = BoxShadow(
    color: YAppColors.darkGrey.withAlpha(20),
    spreadRadius: 7,
    blurRadius: 50,
    offset: const Offset(0, 2)
  );
}
