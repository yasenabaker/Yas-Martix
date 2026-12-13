import 'package:flutter/material.dart';
import 'package:yas_martix/features/product_details/cubits/reviews_cubit/my_review_extension.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/product_details/cubits/reviews_cubit/reviews_cubit.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/star_rating_input.dart';

/// Stars + comment. Saves through [ReviewsCubit] and closes the screen.
class WriteReviewForm extends StatefulWidget {
  final ProductModel product;

  const WriteReviewForm({super.key, required this.product});

  /// Keys used by widget tests.
  static const commentFieldKey = ValueKey("review_comment_field");
  static const submitButtonKey = ValueKey("review_submit_button");

  @override
  State<WriteReviewForm> createState() => _WriteReviewFormState();
}

class _WriteReviewFormState extends State<WriteReviewForm> {
  final _formKey = GlobalKey<FormState>();

  /// Validate only after the first submit, then on every change,
  /// so errors disappear as soon as the user fixes them.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  final _comment = TextEditingController();
  double _rating = 0;
  bool _showRatingError = false;

  /// True when the user already reviewed this product: the form opens
  /// with their review and saving updates it.
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final myReview = context.readMyReview(widget.product.id);
    if (myReview != null) {
      _isEditing = true;
      _rating = myReview.rating;
      _comment.text = myReview.comment;
    }
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    final ratingMissing = _rating < 1;
    setState(() => _showRatingError = ratingMissing);
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    final commentValid = _formKey.currentState!.validate();
    if (ratingMissing || !commentValid) return;

    final user = context.read<AuthCubit>().state.user;
    if (user == null) {
      YHelperFunctions.showSnackBar(
        context,
        "Please sign in to write a review",
      );
      return;
    }
    context.read<ReviewsCubit>().submitReview(
      product: widget.product,
      user: user,
      rating: _rating,
      comment: _comment.text,
    );
    YHelperFunctions.showSnackBar(
      context,
      _isEditing
          ? "Your review is updated"
          : "Thank you! Your review is posted",
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidateMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Stars
          Text("Your rating", style: textTheme.titleMedium),
          const SizedBox(height: YSizes.spaceBtwItems / 2),
          StarRatingInput(
            rating: _rating,
            onChanged: (value) => setState(() {
              _rating = value;
              _showRatingError = false;
            }),
          ),
          if (_showRatingError) ...[
            const SizedBox(height: YSizes.xs),
            Text(
              "Please choose from 1 to 5 stars",
              style: textTheme.labelMedium!.apply(color: YAppColors.red),
            ),
          ],
          const SizedBox(height: YSizes.spaceBtwSections),

          /// Comment
          Text("Your review", style: textTheme.titleMedium),
          const SizedBox(height: YSizes.spaceBtwItems / 2),
          TextFormField(
            key: WriteReviewForm.commentFieldKey,
            controller: _comment,
            minLines: 4,
            maxLines: 6,
            maxLength: 500,
            validator: ReviewsCubit.validateComment,
            decoration: const InputDecoration(
              hintText:
                  "What did you like or dislike? How was the size and quality?",
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: YSizes.spaceBtwSections),

          /// Submit
          AppButton(
            key: WriteReviewForm.submitButtonKey,
            text: _isEditing ? "Update Review" : "Post Review",
            icon: Iconsax.send_1,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
