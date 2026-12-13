import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// "Description" heading with a collapsible text.
class ProductDescription extends StatelessWidget {
  final String description;

  const ProductDescription({super.key, required this.description});

  static const TextStyle _linkStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: YAppColors.primary,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(title: "Description", showSectionButton: false),
        const SizedBox(height: YSizes.spaceBtwItems),
        ReadMoreText(
          description,
          trimLines: 3,
          trimLength: 120,
          trimMode: TrimMode.Length,
          trimCollapsedText: " Show More",
          trimExpandedText: " Show Less",
          moreStyle: _linkStyle,
          lessStyle: _linkStyle,
        ),
      ],
    );
  }
}
