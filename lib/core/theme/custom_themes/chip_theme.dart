import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';

/// Chips and filters. A selected chip is filled with the brand colour, so
/// its label is white like its check mark (ISSUES_LOG UI-01).
class YChipTheme {
  YChipTheme._();

  static TextStyle _label(Color normal) =>
      TextStyle(fontFamily: "Inter", color: normal);

  static final ChipThemeData lightChipTheme = ChipThemeData(
    disabledColor: YAppColors.grey,
    labelStyle: _label(YAppColors.black),
    secondaryLabelStyle: const TextStyle(
      fontFamily: "Inter",
      color: YAppColors.white,
    ),
    selectedColor: YAppColors.primary,
    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
    checkmarkColor: YAppColors.white,
  );

  static final ChipThemeData darkChipTheme = ChipThemeData(
    disabledColor: YAppColors.grey,
    labelStyle: _label(YAppColors.white),
    secondaryLabelStyle: const TextStyle(
      fontFamily: "Inter",
      color: YAppColors.white,
    ),
    selectedColor: YAppColors.primary,
    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
    checkmarkColor: YAppColors.white,
  );
}
