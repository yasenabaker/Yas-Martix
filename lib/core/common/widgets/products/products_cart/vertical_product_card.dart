import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/styles/shadows.dart';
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

class VerticalProductCard extends StatelessWidget {
  final ProductModel product;

  const VerticalProductCard({super.key, required this.product});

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
        width: 180,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          boxShadow: [ShadowStyle.verticalProductShadow],
          borderRadius: BorderRadius.circular(YSizes.productImageRadius),
          color: isDarkMode ? YAppColors.darkerGrey : YAppColors.white,
        ),

        child: Column(
          children: [
            /// Thumbnail, wishlist button, discount tag
            RoundedContainer(
              height: 166,
              padding: const EdgeInsets.all(YSizes.sm),
              backgroundColor: isDarkMode ? YAppColors.dark : YAppColors.light,
              child: Stack(
                children: [
                  /// Thumbnail
                  Center(
                    child: RoundedImage(
                      height: 150,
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
            const SizedBox(height: YSizes.spaceBtwItems / 2),

            /// Details
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: YSizes.sm),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductTitleText(title: product.title, smallSize: true),
                    const SizedBox(height: YSizes.spaceBtwItems / 2),
                    BrandTitleWithVerifyIcon(
                      title: catalog.brandOf(product).name,
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                /// Price
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: YSizes.sm,
                      bottom: YSizes.xs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (product.isOnSale)
                          Text(
                            "\$${product.price.toStringAsFixed(0)}",
                            style: Theme.of(context).textTheme.labelMedium!
                                .apply(decoration: TextDecoration.lineThrough),
                          ),
                        ProductPriceText(
                          price: product.finalPrice.toStringAsFixed(0),
                        ),
                      ],
                    ),
                  ),
                ),

                /// Add To Cart
                ProductCardAddButton(product: product),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
