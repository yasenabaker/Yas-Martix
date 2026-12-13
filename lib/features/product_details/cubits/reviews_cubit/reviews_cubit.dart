import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/review_model.dart';
import 'package:yas_martix/core/data/models/user_model.dart';

part 'reviews_state.dart';

/// Holds the reviews written in the app and keeps each product's
/// average rating and review count up to date.
class ReviewsCubit extends Cubit<ReviewsState> {
  ReviewsCubit() : super(const ReviewsState());

  static const int minCommentLength = 10;

  /// Adds a review. Rating is clamped to 1..5 and the comment is trimmed.
  ReviewModel addReview({
    required ProductModel product,
    required UserModel user,
    required double rating,
    required String comment,
  }) {
    final review = ReviewModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      productId: product.id,
      userName: user.fullName,
      userImage: user.image,
      rating: rating.clamp(1, 5).toDouble(),
      date: DateTime.now(),
      comment: comment.trim(),
    );
    emit(ReviewsState(userReviews: [review, ...state.userReviews]));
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
