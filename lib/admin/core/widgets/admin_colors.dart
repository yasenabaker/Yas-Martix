import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';

/// Admin surface and text colours for both themes, chosen for contrast:
/// on dark, the brand blue as text is only 3.4:1, so links use a lighter
/// blue (6.1:1); buttons and the selected menu item keep the brand blue.
class AdminColors {
  AdminColors._();

  static bool _dark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color page(BuildContext context) =>
      _dark(context) ? YAppColors.black : YAppColors.light;

  static Color card(BuildContext context) =>
      _dark(context) ? YAppColors.dark : YAppColors.white;

  /// A card border on dark, where card and page are close in colour.
  static Color? cardBorder(BuildContext context) =>
      _dark(context) ? const Color(0xFF3A3A3A) : null;

  /// Text that is a link or a name to open (table names, order ids).
  static Color link(BuildContext context) =>
      _dark(context) ? const Color(0xFF8EA0FF) : YAppColors.primary;
}
