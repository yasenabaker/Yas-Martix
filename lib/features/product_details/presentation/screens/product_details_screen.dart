import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/bottom_add_to_cart.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_attributes.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_image_slider.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_meta_data.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/rating_and_share.dart';

/// Expects a [ProductDetailsCubit] above it (provided by the router).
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

                  /// -- Attributes
                  const ProductAttributes(),
                  const SizedBox(height: YSizes.spaceBtwSections),

                  /// -- Checkout Button: adds the selection and opens the cart
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: product.inStock
                          ? () {
                              BottomAddToCart.addSelectionToCart(context);
                              YHelperFunctions.navigateToScreen(
                                context,
                                AppRoutes.cart,
                              );
                            }
                          : null,
                      child: const Text("Buy Now"),
                    ),
                  ),
                  const SizedBox(height: YSizes.spaceBtwSections),

                  /// -- Description
                  const SectionHeading(
                    title: "Description",
                    showSectionButton: false,
                  ),
                  const SizedBox(height: YSizes.spaceBtwItems),
                  ReadMoreText(
                    product.description,
                    trimLines: 3,
                    trimLength: 120,
                    trimMode: TrimMode.Length,
                    trimCollapsedText: " Show More",
                    trimExpandedText: " Show Less",
                    moreStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: YAppColors.primary,
                    ),
                    lessStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: YAppColors.primary,
                    ),
                  ),

                  /// -- Reviews
                  const Divider(),
                  const SizedBox(height: YSizes.spaceBtwItems),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SectionHeading(
                        title: "Reviews (${product.reviewsCount})",
                        showSectionButton: false,
                      ),
                      IconButton(
                        onPressed: () => YHelperFunctions.navigateToScreen(
                          context,
                          AppRoutes.productReviews,
                          arguments: product,
                        ),
                        icon: const Icon(Icons.arrow_forward_ios, size: 18),
                      ),
                    ],
                  ),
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
