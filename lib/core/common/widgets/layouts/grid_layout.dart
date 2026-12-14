import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/extensions/responsive_extension.dart';

/// The app's grid. Shows 2 columns on phones and more on tablets and
/// desktop (each column at least [minItemWidth] wide), and grows the row
/// height with the user's text size.
class GridLayout extends StatelessWidget {
  final int itemCount;
  final Widget? Function(BuildContext, int) itemBuilder;

  /// Row height at normal text size.
  final double mainAxisExtent;

  /// The part of [mainAxisExtent] taken by text; only this part grows.
  final double textHeight;

  /// Narrowest an item may be before the grid drops a column.
  final double minItemWidth;

  const GridLayout({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.mainAxisExtent = 280,
    this.textHeight = 90,
    this.minItemWidth = 160,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            (constraints.maxWidth / (minItemWidth + YSizes.gridViewSpacing))
                .floor()
                .clamp(2, 6);
        return GridView.builder(
          itemCount: itemCount,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: YSizes.gridViewSpacing,
            mainAxisSpacing: YSizes.gridViewSpacing,
            mainAxisExtent: context.textAwareHeight(
              fixed: mainAxisExtent - textHeight,
              text: textHeight,
            ),
          ),
          itemBuilder: itemBuilder,
        );
      },
    );
  }
}
