import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/product_title_and_brand.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/product_card_footer.dart';
import 'package:yas_martix/core/navigation/app_navigator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/styles/shadows.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/common/widgets/products/favorite_icon.dart';
import 'package:yas_martix/core/common/widgets/products/sale_tag.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';

class VerticalProductCard extends StatelessWidget {
  final ProductModel product;

  const VerticalProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);
    final brand = context.read<CatalogCubit>().brandOf(product);

    return GestureDetector(
      onTap: () => AppNavigator.openProduct(context, product),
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
                child: ProductTitleAndBrand(product: product, brand: brand),
              ),
            ),
            const Spacer(),
            ProductCardFooter(
              product: product,
              pricePadding: const EdgeInsets.only(
                left: YSizes.sm,
                bottom: YSizes.xs,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
