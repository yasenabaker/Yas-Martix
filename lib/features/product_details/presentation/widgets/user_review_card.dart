import 'package:yas_martix/core/helpers/app_image.dart';
import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/texts/expandable_text.dart';
import 'package:yas_martix/core/data/models/review_model.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_rating_bar_indicator.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/store_reply_card.dart';

class UserReviewCard extends StatelessWidget {
  final ReviewModel review;

  const UserReviewCard({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(backgroundImage: AppImage.provider(review.userImage)),
            const SizedBox(width: YSizes.spaceBtwItems),
            Text(
              review.userName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItems),

        /// Reviews
        Row(
          children: [
            ProductRatingBarIndicator(rating: review.rating),
            const SizedBox(width: YSizes.spaceBtwItems),
            Text(
              YHelperFunctions.getFormattedDate(
                review.date,
                format: "dd MMM, yyyy",
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItems),
        ExpandableText(review.comment),
        const SizedBox(height: YSizes.spaceBtwItems),
        if (review.storeReply.isNotEmpty)
          StoreReplyCard(reply: review.storeReply),
        const SizedBox(height: YSizes.spaceBtwSections),
      ],
    );
  }
}
