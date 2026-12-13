import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/bottom_add_to_cart.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/buy_now_button.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_attributes.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_description.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_image_slider.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_meta_data.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_reviews_link.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/rating_and_share.dart';

/// Expects a ProductDetailsCubit above it (provided by the router).
class ProductDetailsScreen extends StatelessWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const BottomAddToCart(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// 1- Product Image Slider
            const ProductImageSlider(),

            /// 2- Product Details
            Padding(
              padding: const EdgeInsets.only(
                right: YSizes.defaultSpace,
                left: YSizes.defaultSpace,
                bottom: YSizes.defaultSpace,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// - Rating & Share Button
                  RatingAndShare(product: product),

                  /// - Price, Title, Stock, & Brand
                  ProductMetaData(product: product),
                  const SizedBox(height: YSizes.spaceBtwSections),

                  /// -- Colours & Sizes
                  const ProductAttributes(),
                  const SizedBox(height: YSizes.spaceBtwSections),

                  /// -- Buy Now
                  const BuyNowButton(),
                  const SizedBox(height: YSizes.spaceBtwSections),

                  /// -- Description
                  ProductDescription(description: product.description),

                  /// -- Reviews
                  const Divider(),
                  const SizedBox(height: YSizes.spaceBtwItems),
                  ProductReviewsLink(product: product),
                  const SizedBox(height: YSizes.spaceBtwSections),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
