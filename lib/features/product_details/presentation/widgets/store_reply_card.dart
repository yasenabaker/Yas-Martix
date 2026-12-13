import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/texts/expandable_text.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

/// The store's answer under a review. The name and the reply both start
/// from the same left edge.
class StoreReplyCard extends StatelessWidget {
  final String reply;

  const StoreReplyCard({super.key, required this.reply});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return RoundedContainer(
      width: double.infinity,
      backgroundColor: isDarkMode ? YAppColors.darkerGrey : YAppColors.grey,
      padding: const EdgeInsets.all(YSizes.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Yas-Martix Store",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: YSizes.spaceBtwItems / 2),
          ExpandableText(reply, trimLength: 90),
        ],
      ),
    );
  }
}
