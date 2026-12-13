import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/overall_product_ratings.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_rating_bar_indicator.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/user_review_card.dart';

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

              /// Overall Product Ratings
              OverallProductRatings(rating: product.rating),
              ProductRatingBarIndicator(rating: product.rating),
              Text(
                "${product.reviewsCount} reviews",
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: YSizes.spaceBtwSections),

              /// User Reviews List
              CatalogBuilder(
                builder: (context, catalog) => Column(
                  children: catalog.reviews
                      .map((review) => UserReviewCard(review: review))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
