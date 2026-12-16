import 'package:flutter/widgets.dart';

/// The course's breakpoints (video 62): desktop from 1366px, tablet from
/// 768px, mobile below.
class AdminBreakpoints {
  AdminBreakpoints._();

  static const double desktop = 1366;
  static const double tablet = 768;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktop;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < tablet;
}
