import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Yellow "-25%" label.
class SaleTag extends StatelessWidget {
  final int percentage;

  const SaleTag({super.key, required this.percentage});

  @override
  Widget build(BuildContext context) {
    return RoundedContainer(
      radius: YSizes.sm,
      backgroundColor: YAppColors.secondary.withAlpha(190),
      padding: const EdgeInsets.symmetric(
        horizontal: YSizes.sm,
        vertical: YSizes.xs,
      ),
      child: Text(
        "-$percentage%",
        style: Theme.of(
          context,
        ).textTheme.labelLarge!.apply(color: YAppColors.black),
      ),
    );
  }
}
