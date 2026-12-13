part of 'reviews_cubit.dart';

class ReviewsState {
  /// Reviews written in the app, newest first.
  final List<ReviewModel> userReviews;

  const ReviewsState({this.userReviews = const []});

  List<ReviewModel> reviewsFor(String productId) =>
      userReviews.where((review) => review.productId == productId).toList();

  /// The review [userId] wrote for [productId], or null if they have not yet.
  ReviewModel? reviewOf(String productId, String userId) {
    for (final review in userReviews) {
      if (review.productId == productId && review.userId == userId) {
        return review;
      }
    }
    return null;
  }

  /// The catalogue rating and count combined with the reviews written in the app.
  RatingSummary summaryFor(ProductModel product) {
    final written = reviewsFor(product.id);
    final count = product.reviewsCount + written.length;
    if (count == 0) return const RatingSummary(rating: 0, count: 0);

    final total =
        product.rating * product.reviewsCount +
        written.fold<double>(0, (sum, review) => sum + review.rating);
    return RatingSummary(rating: total / count, count: count);
  }
}

class RatingSummary {
  final double rating;
  final int count;

  const RatingSummary({required this.rating, required this.count});
}
