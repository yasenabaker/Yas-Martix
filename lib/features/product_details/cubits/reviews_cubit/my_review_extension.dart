import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/review_model.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/product_details/cubits/reviews_cubit/reviews_cubit.dart';

/// The signed-in user's own review of a product, looked up in one place
/// for the reviews button, the screen title and the form.
extension MyReview on BuildContext {
  /// Rebuilds the widget when the review or the user changes.
  ReviewModel? watchMyReview(String productId) {
    final email = watch<AuthCubit>().state.user?.email;
    if (email == null) return null;
    return watch<ReviewsCubit>().state.reviewOf(productId, email);
  }

  /// One-time read, e.g. to fill the form when it opens.
  ReviewModel? readMyReview(String productId) {
    final email = read<AuthCubit>().state.user?.email;
    if (email == null) return null;
    return read<ReviewsCubit>().state.reviewOf(productId, email);
  }
}
