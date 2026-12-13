import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/features/product_details/cubits/reviews_cubit/reviews_cubit.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/user_review_card.dart';

/// Reviews written in the app first (newest first), then the catalogue reviews.
class ReviewsList extends StatelessWidget {
  final ProductModel product;

  const ReviewsList({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final written = context.watch<ReviewsCubit>().state.reviewsFor(product.id);

    return CatalogBuilder(
      builder: (context, catalog) {
        final reviews = [
          ...written,
          ...catalog.reviews.where((review) => review.isFor(product.id)),
        ];
        return Column(
          children: reviews
              .map(
                (review) =>
                    UserReviewCard(key: ValueKey(review.id), review: review),
              )
              .toList(),
        );
      },
    );
  }
}
