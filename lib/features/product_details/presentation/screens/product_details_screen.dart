import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/bottom_add_to_cart.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_attributes.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_image_slider.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_meta_data.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/rating_and_share.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    //final bool isDarkMode = YHelperFunctions.isDarkMode(context);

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
                children: [
                  /// - Rating & Share Button
                  const RatingAndShare(),

                  /// - Price, Title, Stock, & Brand
                  const ProductMetaData(),

                  /// -- Attributes
                  const ProductAttributes(),
                  const SizedBox(height: YSizes.spaceBtwSections),

                  /// -- Checkout Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      child: Text("Checkout"),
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
                    "Designed for everyday use with reliable performance. Premium quality that delivers real value every day. Simple design. Powerful performance. Built with care to last longer and perform better. Everything you need, nothing you don’t. Smart design made for real life.",
                    trimLines: 3,
                    trimLength: 120,
                    trimMode: TrimMode.Length,
                    trimCollapsedText: "Show More",
                    trimExpandedText: "Show Less",
                    moreStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: YAppColors.primary,
                    ),
                    lessStyle: TextStyle(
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
                      const SectionHeading(
                        title: "Reviews",
                        showSectionButton: false,
                      ),
                      IconButton(
                        onPressed: () => YHelperFunctions.navigateToScreen(
                          context,
                          AppRoutes.productReviews,
                        ),
                        icon: Icon(Icons.arrow_forward_ios, size: 18),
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
