import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/texts/brand_title_text.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';

import '../../../constants/sizes.dart';

class BrandTitleWithVerifyIcon extends StatelessWidget {
  final String title;
  final int maxLines;
  final Color? textColor, iconColor;
  final TextAlign? textAlign;
  final TextSizes brandTextSize;

  const BrandTitleWithVerifyIcon({
    super.key,
    required this.title,
    this.maxLines = 1,
    this.textColor,
    this.iconColor = YAppColors.primary,
    this.textAlign = TextAlign.center,
    this.brandTextSize = TextSizes.small,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: BrandTitleText(
            title: title,
            textColor: textColor,
            textAlign: textAlign,
            maxLines: maxLines,
            brandTextSizes: brandTextSize,
          ),
        ),
        const SizedBox(width: YSizes.sm),
        Icon(Iconsax.verify5, color: iconColor, size: YSizes.iconSx),
      ],
    );
  }
}
