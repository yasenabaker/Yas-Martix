import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/common/widgets/texts/expandable_text.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// "Description" heading with a collapsible text.
class ProductDescription extends StatelessWidget {
  final String description;

  const ProductDescription({super.key, required this.description});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(title: "Description", showSectionButton: false),
        const SizedBox(height: YSizes.spaceBtwItems),
        ExpandableText(
          description.trim().isEmpty
              ? "The store hasn't added a description for this product yet."
              : description,
          trimLength: 120,
          moreText: " Show More",
          lessText: " Show Less",
        ),
      ],
    );
  }
}
