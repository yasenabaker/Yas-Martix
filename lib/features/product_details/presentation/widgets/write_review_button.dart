import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

/// Bottom button on the reviews screen.
class WriteReviewButton extends StatelessWidget {
  final ProductModel product;

  const WriteReviewButton({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(YSizes.defaultSpace),
        child: ElevatedButton.icon(
          onPressed: () => YHelperFunctions.navigateToScreen(
            context,
            AppRoutes.writeReview,
            arguments: product,
          ),
          icon: const Icon(Iconsax.edit),
          label: const Text("Write a Review"),
        ),
      ),
    );
  }
}
