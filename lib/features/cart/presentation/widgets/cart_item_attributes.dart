import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/data/models/cart_item_model.dart';

/// "Color: Black  Size: EU 42" and, when asked, the quantity "x2".
class CartItemAttributes extends StatelessWidget {
  final CartItemModel item;
  final bool showQuantity;

  const CartItemAttributes({
    super.key,
    required this.item,
    this.showQuantity = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = textTheme.bodySmall!.copyWith(
      color: YAppColors.darkGrey,
    );
    final attributes = [
      if (item.color != null) ("Color: ", item.color!),
      if (item.size != null) ("  Size: ", item.size!),
    ];

    return Text.rich(
      TextSpan(
        children: [
          for (final (label, value) in attributes) ...[
            TextSpan(text: label, style: labelStyle),
            TextSpan(text: value, style: textTheme.bodyLarge),
          ],
          if (showQuantity)
            TextSpan(text: "   x${item.quantity}", style: textTheme.bodyLarge),
        ],
      ),
    );
  }
}
