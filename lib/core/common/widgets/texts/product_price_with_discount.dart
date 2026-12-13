import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/texts/product_price_text.dart';
import 'package:yas_martix/core/data/models/product_model.dart';

/// Final price, with the original price crossed out above it when on sale.
class ProductPriceWithDiscount extends StatelessWidget {
  final ProductModel product;

  const ProductPriceWithDiscount({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (product.isOnSale)
          Text(
            "\$${product.price.toStringAsFixed(0)}",
            style: Theme.of(context).textTheme.labelMedium!.apply(
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ProductPriceText(price: product.finalPrice.toStringAsFixed(0)),
      ],
    );
  }
}
