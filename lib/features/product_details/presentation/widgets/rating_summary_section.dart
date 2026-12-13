import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/features/product_details/cubits/reviews_cubit/reviews_cubit.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/overall_product_ratings.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_rating_bar_indicator.dart';

/// Big average, star bars and the total number of reviews.
/// Rebuilds when a new review is posted.
class RatingSummarySection extends StatelessWidget {
  final ProductModel product;

  const RatingSummarySection({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final summary = context.watch<ReviewsCubit>().state.summaryFor(product);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OverallProductRatings(rating: summary.rating),
        ProductRatingBarIndicator(rating: summary.rating),
        Text(
          "${summary.count} reviews",
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
