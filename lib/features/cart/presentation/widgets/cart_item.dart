import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/common/widgets/products/cart/product_quantity_with_add_remove_button.dart';
import 'package:yas_martix/core/common/widgets/texts/brand_title_with_verify_icon.dart';
import 'package:yas_martix/core/common/widgets/texts/product_price_text.dart';
import 'package:yas_martix/core/common/widgets/texts/product_title_text.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/cart_item_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/cart/presentation/widgets/cart_item_attributes.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';

class CartItem extends StatelessWidget {
  final CartItemModel item;
  final bool showAddRemoveButton;

  const CartItem({
    super.key,
    required this.item,
    this.showAddRemoveButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);
    final brand = context.read<CatalogCubit>().brandOf(item.product);
    final cartCubit = context.read<CartCubit>();

    /// Item in Cart
    return Row(
      children: [
        /// Image
        RoundedImage(
          imageURL: item.product.thumbnail,
          width: showAddRemoveButton ? 80 : 60,
          height: showAddRemoveButton ? 105 : 70,
          padding: const EdgeInsets.all(YSizes.sm),
          backgroundColor: isDarkMode
              ? YAppColors.darkerGrey
              : YAppColors.light,
        ),
        const SizedBox(width: YSizes.spaceBtwItems),

        /// Title, Price & Attributes
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrandTitleWithVerifyIcon(title: brand?.name ?? ""),
              ProductTitleText(title: item.product.title, maxLines: 1),

              /// Attributes
              CartItemAttributes(
                item: item,
                showQuantity: !showAddRemoveButton,
              ),

              /// Quantity & Price
              if (showAddRemoveButton) ...[
                const SizedBox(height: YSizes.spaceBtwItems),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ProductQuantityWithAddRemoveButton(
                      quantity: item.quantity,
                      onAdd: item.quantity < item.product.stock
                          ? () => cartCubit.increaseQuantity(item.key)
                          : null,
                      onRemove: () => cartCubit.decreaseQuantity(item.key),
                    ),
                    const SizedBox(width: YSizes.sm),
                    // Large quantities and totals shrink instead of
                    // overflowing on small phones with large text.
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: ProductPriceText(
                          price: item.totalPrice.toStringAsFixed(0),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
