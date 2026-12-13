import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/utils/device/device_utility.dart';

class ProductRatingProgressIndicator extends StatelessWidget {
  const ProductRatingProgressIndicator({
    super.key,
    required this.text,
    required this.value,
  });

  final String text;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Expanded(
          flex: 11,
          child: SizedBox(
            width: YDeviceUtils.getScreenWidth(context) * 0.8,
            child: LinearProgressIndicator(
              value: value,
              minHeight: 11,
              backgroundColor: YAppColors.grey,
              valueColor: const AlwaysStoppedAnimation(YAppColors.primary),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      ],
    );
  }
}
