import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/common/widgets/products/favorite_icon.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/product_card_add_button.dart';
import 'package:yas_martix/core/common/widgets/products/sale_tag.dart';
import 'package:yas_martix/core/common/widgets/texts/brand_title_with_verify_icon.dart';
import 'package:yas_martix/core/common/widgets/texts/product_price_text.dart';
import 'package:yas_martix/core/common/widgets/texts/product_title_text.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';

class HorizontalProductCard extends StatelessWidget {
  final ProductModel product;

  const HorizontalProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);
    final catalog = context.read<CatalogCubit>().state as CatalogLoaded;

    return GestureDetector(
      onTap: () => YHelperFunctions.navigateToScreen(
        context,
        AppRoutes.productDetails,
        arguments: product,
      ),
      child: Container(
        width: 310,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(YSizes.productImageRadius),
          color: isDarkMode ? YAppColors.darkerGrey : YAppColors.lightContainer,
        ),

        child: Row(
          children: [
            /// Thumbnail
            RoundedContainer(
              height: 120,
              padding: const EdgeInsets.all(YSizes.sm),
              backgroundColor: isDarkMode ? YAppColors.dark : YAppColors.white,
              child: Stack(
                children: [
                  /// Thumbnail Image
                  SizedBox(
                    height: 120,
                    width: 120,
                    child: RoundedImage(
                      imageURL: product.thumbnail,
                      applyImageRadius: true,
                    ),
                  ),

                  /// -- Sale Tag
                  if (product.isOnSale)
                    Positioned(
                      top: 12,
                      child: SaleTag(percentage: product.discountPercentage),
                    ),

                  /// -- Favorite Icon Button
                  Positioned(
                    top: 0,
                    right: 0,
                    child: FavoriteIcon(productId: product.id),
                  ),
                ],
              ),
            ),

            /// Details
            SizedBox(
              width: 172,
              child: Padding(
                padding: const EdgeInsets.only(top: YSizes.sm, left: YSizes.sm),
                child: Column(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProductTitleText(title: product.title, smallSize: true),
                        const SizedBox(height: YSizes.spaceBtwItems / 2),
                        BrandTitleWithVerifyIcon(
                          title: catalog.brandOf(product).name,
                        ),
                      ],
                    ),

                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        /// Pricing
                        Flexible(
                          child: ProductPriceText(
                            price: product.finalPrice.toStringAsFixed(0),
                          ),
                        ),

                        /// Add To Cart Button
                        ProductCardAddButton(product: product),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
