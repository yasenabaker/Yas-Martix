import 'package:flutter/widgets.dart';

/// Screen-size helpers shared by every layout, so breakpoints and
/// text-aware heights are defined once.
extension Responsive on BuildContext {
  /// Largest text size the app follows from the phone settings.
  /// Text still grows for people who need it, without breaking layouts.
  static const double maxTextScale = 1.3;

  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Phones are narrower than 600, tablets up to 1024, then desktop/web.
  bool get isPhone => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 1024;
  bool get isDesktop => screenWidth >= 1024;

  /// A height made of a fixed part (images, padding) and a text part.
  /// The text part grows with the user's text size, the fixed part does not.
  /// Use it for every fixed-height box that contains text.
  double textAwareHeight({required double fixed, required double text}) =>
      fixed + MediaQuery.textScalerOf(this).scale(text);
}
