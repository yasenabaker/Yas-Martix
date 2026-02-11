import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_rating_bar_indicator.dart';

class UserReviewCard extends StatelessWidget {
  const UserReviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDrakMode = YHelperFunctions.isDarkMode(context);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundImage: AssetImage(YImageStrings.user),
                ),
                const SizedBox(width: YSizes.spaceBtwItmes),
                Text("John Doe", style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            IconButton(onPressed: () {}, icon: Icon(Icons.more_vert)),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItmes),

        /// Reviews
        Row(
          children: [
            const ProductRatingBarIndicator(rating: 5),
            const SizedBox(width: YSizes.spaceBtwItmes),
            Text("01 Jan, 2026", style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItmes),
        ReadMoreText(
          "Designed for everyday use with reliable performance. Premium quality that delivers real value every day. Simple design. Powerful performance. Built with care to last longer and perform better. Everything you need, nothing you don’t. Smart design made for real life.",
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
        const SizedBox(height: YSizes.spaceBtwItmes),

        RoundedContainer(
          backgroundColor: isDrakMode ? YAppColors.darkerGrey : YAppColors.grey,
          padding: const EdgeInsets.all(YSizes.md),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Yas's Store",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    "02 Oct, 2026",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: YSizes.spaceBtwItmes),

              ReadMoreText(
                "Designed for everyday use with reliable performance. Premium quality that delivers real value every day. Simple design. Powerful performance. Built with care to last longer and perform better. Everything you need, nothing you don’t. Smart design made for real life.",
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
