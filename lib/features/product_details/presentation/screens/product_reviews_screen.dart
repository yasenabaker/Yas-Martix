import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/rating_summary_section.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/reviews_list.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/write_review_button.dart';

class ProductReviewsScreen extends StatelessWidget {
  final ProductModel product;

  const ProductReviewsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Appbar
      appBar: const CustomAppBar(
        title: Text("Reviews & Rating"),
        showBackArrow: true,
      ),

      /// Body
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Title
              Text(
                "Ratings and reviews are from customers who bought ${product.title}.",
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: YSizes.spaceBtwItems),

              /// Average, star bars & count
              RatingSummarySection(product: product),
              const SizedBox(height: YSizes.spaceBtwSections),

              /// Reviews
              ReviewsList(product: product),
            ],
          ),
        ),
      ),

      /// Write a Review
      bottomNavigationBar: WriteReviewButton(product: product),
    );
  }
}
