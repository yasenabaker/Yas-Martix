import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/review_model.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/features/product_details/cubits/reviews_cubit/reviews_cubit.dart';

const _product = ProductModel(
  id: "p1",
  title: "Shoe",
  brandId: "b",
  categoryIds: ["c"],
  price: 100,
  stock: 3,
  rating: 4.0,
  reviewsCount: 4,
  images: ["image.png"],
);

const _user = UserModel(
  firstName: "Test",
  lastName: "User",
  userName: "test",
  email: "test@example.com",
  phoneNumber: "01000000000",
  image: "user.png",
);

void main() {
  late ReviewsCubit cubit;

  setUp(() => cubit = ReviewsCubit());
  tearDown(() => cubit.close());

  const _otherUser = UserModel(
    firstName: "Other",
    lastName: "Buyer",
    userName: "other",
    email: "other@example.com",
    phoneNumber: "01100000000",
    image: "other.png",
  );

  test("a new review is stored first and linked to the product", () {
    cubit.submitReview(
      product: _product,
      user: _otherUser,
      rating: 3,
      comment: "First review here",
    );
    final mine = cubit.submitReview(
      product: _product,
      user: _user,
      rating: 5,
      comment: "  Second review here  ",
    );

    final reviews = cubit.state.reviewsFor("p1");
    expect(reviews.length, 2);
    expect(reviews.first.id, mine.id);
    expect(mine.comment, "Second review here");
    expect(mine.userName, "Test User");
    expect(cubit.state.reviewOf("p1", _user.email)?.id, mine.id);
    expect(cubit.state.reviewsFor("other"), isEmpty);
  });

  test("one review per user per product: submitting again updates it", () {
    final first = cubit.submitReview(
      product: _product,
      user: _user,
      rating: 2,
      comment: "Not great at first",
    );
    final updated = cubit.submitReview(
      product: _product,
      user: _user,
      rating: 5,
      comment: "Better after a week",
    );

    final reviews = cubit.state.reviewsFor("p1");
    expect(reviews.length, 1);
    expect(updated.id, first.id);
    expect(reviews.single.rating, 5);
    expect(reviews.single.comment, "Better after a week");
    // The count does not grow when a review is edited.
    expect(cubit.state.summaryFor(_product).count, 5);
  });

  test("average and count include the new review", () {
    // catalogue: 4 reviews averaging 4.0 -> total 16; add a 5 -> 21 / 5 = 4.2
    cubit.submitReview(
      product: _product,
      user: _user,
      rating: 5,
      comment: "Great product!",
    );

    final summary = cubit.state.summaryFor(_product);
    expect(summary.count, 5);
    expect(summary.rating, closeTo(4.2, 0.0001));
  });

  test("rating is kept between 1 and 5", () {
    final low = cubit.submitReview(
      product: _product,
      user: _user,
      rating: 0,
      comment: "Low rating test",
    );
    final high = cubit.submitReview(
      product: _product,
      user: _otherUser,
      rating: 9,
      comment: "High rating test",
    );

    expect(low.rating, 1);
    expect(high.rating, 5);
  });

  test("comment validation", () {
    expect(ReviewsCubit.validateComment(""), isNotNull);
    expect(ReviewsCubit.validateComment("too short"), isNotNull);
    expect(ReviewsCubit.validateComment("Long enough comment"), isNull);
  });

  test("shared sample reviews match every product", () {
    final review = ReviewModel(
      id: "r",
      userName: "A",
      userImage: "a.png",
      rating: 5,
      date: DateTime(2026),
      comment: "Sample",
    );
    expect(review.isFor("p1"), isTrue);
    expect(review.isFor("p2"), isTrue);
  });
}
