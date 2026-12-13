import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/product_card_add_button.dart';
import 'package:yas_martix/core/common/widgets/texts/product_price_with_discount.dart';
import 'package:yas_martix/core/data/models/product_model.dart';

/// Price (with the old price when on sale) and the + button.
/// Shared by the vertical and horizontal product cards.
class ProductCardFooter extends StatelessWidget {
  final ProductModel product;

  /// Space around the price, so it lines up with the card's text.
  final EdgeInsetsGeometry pricePadding;

  const ProductCardFooter({
    super.key,
    required this.product,
    this.pricePadding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Padding(
            padding: pricePadding,
            child: ProductPriceWithDiscount(product: product),
          ),
        ),
        ProductCardAddButton(product: product),
      ],
    );
  }
}
