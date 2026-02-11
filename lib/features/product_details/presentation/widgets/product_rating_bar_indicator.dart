import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/app_colors.dart';

class ProductRatingBarIndicator extends StatelessWidget {
  final double rating;
  const ProductRatingBarIndicator({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return RatingBarIndicator(
      rating: rating,
      unratedColor: YAppColors.grey,
      itemSize: 20,
      itemBuilder: (_, _) =>
          const Icon(Iconsax.star1, color: YAppColors.primary),
    );
  }
}
