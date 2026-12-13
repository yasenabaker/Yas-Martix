import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

/// "Reviews (n)" row that opens the reviews screen.
class ProductReviewsLink extends StatelessWidget {
  final ProductModel product;

  const ProductReviewsLink({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    void openReviews() => YHelperFunctions.navigateToScreen(
      context,
      AppRoutes.productReviews,
      arguments: product,
    );

    return GestureDetector(
      onTap: openReviews,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SectionHeading(
            title: "Reviews (${product.reviewsCount})",
            showSectionButton: false,
          ),
          IconButton(
            onPressed: openReviews,
            tooltip: "Open reviews",
            icon: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
        ],
      ),
    );
  }
}
