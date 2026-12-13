import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/product_card_add_button.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/vertical_product_card.dart';
import 'package:yas_martix/core/common/widgets/products/favorite_icon.dart';

import 'widget_test_helpers.dart';

void main() {
  late TestCubits cubits;

  setUp(() async {
    cubits = TestCubits();
    await cubits.load();
  });
  tearDown(() => cubits.dispose());

  Future<void> pumpCard(WidgetTester tester, String productId) async {
    final product = cubits.loaded.productById(productId)!;
    await tester.pumpWidget(
      cubits.wrap(
        Center(
          child: SizedBox(
            width: 180,
            height: 290,
            child: VerticalProductCard(product: product),
          ),
        ),
      ),
    );
  }

  testWidgets("shows title, brand, sale tag and both prices", (tester) async {
    await pumpCard(tester, "p001"); // 220 -> 189, Jordan

    expect(find.text("Air Jordan High Black & Red"), findsOneWidget);
    expect(find.text("Jordan"), findsOneWidget);
    expect(find.text("-14%"), findsOneWidget);
    expect(find.text("\$220"), findsOneWidget);
    expect(find.text("\$189"), findsOneWidget);
  });

  testWidgets("no sale tag when the product is not on sale", (tester) async {
    await pumpCard(tester, "p002");

    expect(find.textContaining("%"), findsNothing);
  });

  testWidgets("the + button adds the product to the cart", (tester) async {
    await pumpCard(tester, "p001");

    await tester.tap(find.byType(ProductCardAddButton));
    await tester.pump();

    expect(cubits.cart.state.itemsCount, 1);
    expect(find.text("1"), findsOneWidget); // count shown on the button
  });

  testWidgets("the heart toggles the wishlist", (tester) async {
    await pumpCard(tester, "p001");

    await tester.tap(find.byType(FavoriteIcon));
    await tester.pump();
    expect(cubits.wishlist.state.isFavorite("p001"), isTrue);

    await tester.tap(find.byType(FavoriteIcon));
    await tester.pump();
    expect(cubits.wishlist.state.isFavorite("p001"), isFalse);
  });
}
