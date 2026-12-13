import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// The standard scrollable body of a screen with the app's default padding.
/// Change the padding here and every screen follows.
class PageBody extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const PageBody({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(YSizes.defaultSpace),
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(padding: padding, child: child),
    );
  }
}
