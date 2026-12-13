import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/data/models/review_model.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_rating_bar_indicator.dart';

class UserReviewCard extends StatelessWidget {
  final ReviewModel review;

  const UserReviewCard({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                CircleAvatar(backgroundImage: AssetImage(review.userImage)),
                const SizedBox(width: YSizes.spaceBtwItems),
                Text(
                  review.userName,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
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
        ReadMoreText(
          review.comment,
          //trimLines: 2,
          trimLength: 100,
          trimMode: TrimMode.Length,
          trimCollapsedText: " Read More",
          trimExpandedText: " Read Less",
          moreStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: YAppColors.primary,
          ),
          lessStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: YAppColors.primary,
          ),
        ),
        const SizedBox(height: YSizes.spaceBtwItems),

        if (review.storeReply.isNotEmpty)
          RoundedContainer(
            backgroundColor: isDarkMode
                ? YAppColors.darkerGrey
                : YAppColors.grey,
            padding: const EdgeInsets.all(YSizes.md),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Yas-Martix Store",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: YSizes.spaceBtwItems),

                ReadMoreText(
                  review.storeReply,
                  //trimLines: 2,
                  trimLength: 90,
                  trimMode: TrimMode.Length,
                  trimCollapsedText: " Read More",
                  trimExpandedText: " Read Less",
                  moreStyle: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: YAppColors.primary,
                  ),
                  lessStyle: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: YAppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: YSizes.spaceBtwSections),
      ],
    );
  }
}
