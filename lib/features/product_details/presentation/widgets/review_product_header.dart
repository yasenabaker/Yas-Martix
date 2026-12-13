import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/common/widgets/texts/product_title_text.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

/// Product image and title at the top of the write-review screen.
class ReviewProductHeader extends StatelessWidget {
  final ProductModel product;

  const ReviewProductHeader({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Row(
      children: [
        RoundedImage(
          imageURL: product.thumbnail,
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(YSizes.sm),
          backgroundColor: isDarkMode
              ? YAppColors.darkerGrey
              : YAppColors.light,
        ),
        const SizedBox(width: YSizes.spaceBtwItems),
        Expanded(child: ProductTitleText(title: product.title, maxLines: 2)),
      ],
    );
  }
}
