import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/app_colors.dart';

/// Tappable 1-5 stars.
class StarRatingInput extends StatelessWidget {
  final double rating;
  final ValueChanged<double> onChanged;

  const StarRatingInput({
    super.key,
    required this.rating,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RatingBar.builder(
      initialRating: rating,
      minRating: 1,
      itemCount: 5,
      itemSize: 40,
      glow: false,
      unratedColor: YAppColors.grey,
      itemPadding: const EdgeInsets.symmetric(horizontal: 4),
      itemBuilder: (_, _) =>
          const Icon(Iconsax.star1, color: YAppColors.primary),
      onRatingUpdate: onChanged,
    );
  }
}
