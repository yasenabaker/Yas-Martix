import 'package:flutter/material.dart';
import 'package:yas_martix/features/product_details/cubits/reviews_cubit/my_review_extension.dart';
import 'package:yas_martix/core/navigation/app_navigator.dart';
import 'package:yas_martix/core/common/widgets/buttons/bottom_action_bar.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/data/models/product_model.dart';

/// Bottom button on the reviews screen.
/// Shows "Edit Your Review" once the user has reviewed the product.
class WriteReviewButton extends StatelessWidget {
  final ProductModel product;

  const WriteReviewButton({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final hasReviewed = context.watchMyReview(product.id) != null;

    return BottomActionBar(
      child: AppButton(
        text: hasReviewed ? "Edit Your Review" : "Write a Review",
        icon: Iconsax.edit,
        onPressed: () => AppNavigator.writeReview(context, product),
      ),
    );
  }
}
