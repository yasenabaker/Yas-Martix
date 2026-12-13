import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/star_rating_input.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/write_review_form.dart';

import 'widget_test_helpers.dart';

void main() {
  late TestCubits cubits;

  setUp(() async {
    cubits = TestCubits();
    await cubits.load();
  });
  tearDown(() => cubits.dispose());

  Future<void> pumpForm(WidgetTester tester) async {
    final product = cubits.loaded.productById("p001")!;
    await tester.pumpWidget(
      cubits.wrap(
        SingleChildScrollView(child: WriteReviewForm(product: product)),
      ),
    );
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(WriteReviewForm.submitButtonKey));
    await tester.tap(find.byKey(WriteReviewForm.submitButtonKey));
    await tester.pump();
  }

  testWidgets("shows errors and saves nothing when empty", (tester) async {
    await pumpForm(tester);
    await submit(tester);

    expect(find.text("Please choose from 1 to 5 stars"), findsOneWidget);
    expect(
      find.text("Please write a few words about the product"),
      findsOneWidget,
    );
    expect(cubits.reviews.state.userReviews, isEmpty);
  });

  testWidgets("the comment error disappears as soon as it is fixed", (
    tester,
  ) async {
    await pumpForm(tester);
    await submit(tester);
    expect(
      find.text("Please write a few words about the product"),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(WriteReviewForm.commentFieldKey),
      "A long enough comment",
    );
    await tester.pump();

    expect(
      find.text("Please write a few words about the product"),
      findsNothing,
    );
  });

  testWidgets("a rating and a comment post the review", (tester) async {
    await pumpForm(tester);

    // Tap the right edge of the star bar: 5 stars.
    final stars = tester.getRect(find.byType(StarRatingInput));
    await tester.tapAt(Offset(stars.right - 10, stars.center.dy));
    await tester.pump();
    await tester.enterText(
      find.byKey(WriteReviewForm.commentFieldKey),
      "Comfortable and true to size.",
    );
    await submit(tester);

    final reviews = cubits.reviews.state.reviewsFor("p001");
    expect(reviews.length, 1);
    expect(reviews.first.rating, 5);
    expect(reviews.first.comment, "Comfortable and true to size.");
  });

  testWidgets("an existing review opens for editing and is updated", (
    tester,
  ) async {
    final product = cubits.loaded.productById("p001")!;
    cubits.reviews.submitReview(
      product: product,
      user: cubits.auth.state.user!,
      rating: 2,
      comment: "My first opinion here.",
    );
    await pumpForm(tester);

    // The form starts with the saved review and offers to update it.
    expect(find.text("My first opinion here."), findsOneWidget);
    expect(find.text("Update Review"), findsOneWidget);

    await tester.enterText(
      find.byKey(WriteReviewForm.commentFieldKey),
      "Changed my mind, very good.",
    );
    await submit(tester);

    final reviews = cubits.reviews.state.reviewsFor("p001");
    expect(reviews.length, 1);
    expect(reviews.single.comment, "Changed my mind, very good.");
    expect(reviews.single.rating, 2);
  });
}
