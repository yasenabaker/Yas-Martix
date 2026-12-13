import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/review_model.dart';
import 'package:yas_martix/core/data/models/user_model.dart';

part 'reviews_state.dart';

/// Holds the reviews written in the app and keeps each product's
/// average rating and review count up to date.
///
/// Like Google Play and Amazon, each user has one review per product:
/// submitting again updates that review instead of adding a new one.
class ReviewsCubit extends Cubit<ReviewsState> {
  ReviewsCubit() : super(const ReviewsState());

  static const int minCommentLength = 10;

  /// Saves the user's review of [product], or updates it if one exists.
  /// Rating is clamped to 1..5 and the comment is trimmed.
  /// The saved review moves to the top with today's date.
  ReviewModel submitReview({
    required ProductModel product,
    required UserModel user,
    required double rating,
    required String comment,
  }) {
    final existing = state.reviewOf(product.id, user.email);
    final review = ReviewModel(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      productId: product.id,
      userId: user.email,
      userName: user.fullName,
      userImage: user.image,
      rating: rating.clamp(1, 5).toDouble(),
      date: DateTime.now(),
      comment: comment.trim(),
    );
    final others = state.userReviews.where((r) => r.id != review.id);
    emit(ReviewsState(userReviews: [review, ...others]));
    return review;
  }

  /// Form validation lives here so the rule is tested once and reused.
  static String? validateComment(String? value) {
    final text = value?.trim() ?? "";
    if (text.isEmpty) return "Please write a few words about the product";
    if (text.length < minCommentLength) {
      return "At least $minCommentLength characters";
    }
    return null;
  }
}
