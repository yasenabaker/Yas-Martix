import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/common/widgets/products/cart/product_quantity_with_add_remove_button.dart';
import 'package:yas_martix/features/cart/presentation/screens/cart_screen.dart';

import 'widget_test_helpers.dart';

void main() {
  late TestCubits cubits;

  setUp(() async {
    cubits = TestCubits();
    await cubits.load();
  });
  tearDown(() => cubits.dispose());

  testWidgets("empty cart shows the empty state and no checkout button", (
    tester,
  ) async {
    await tester.pumpWidget(cubits.wrap(const CartScreen()));

    expect(find.text("Your cart is empty"), findsOneWidget);
    expect(find.textContaining("Checkout"), findsNothing);
  });

  testWidgets("the + button increases the quantity and the total", (
    tester,
  ) async {
    cubits.cart.addToCart(cubits.loaded.productById("p004")!);

    await tester.pumpWidget(cubits.wrap(const CartScreen()));
    await tester.pump();
    await tester.tap(
      find.byKey(ProductQuantityWithAddRemoveButton.addButtonKey),
    );
    await tester.pump();

    expect(cubits.cart.state.itemsCount, 2);
    expect(find.text("Checkout \$240.00"), findsOneWidget);
  });

  testWidgets("cart with items shows the checkout total", (tester) async {
    final product = cubits.loaded.productById("p004")!; // sale price 120
    cubits.cart.addToCart(product, quantity: 2);

    await tester.pumpWidget(cubits.wrap(const CartScreen()));
    await tester.pump();

    expect(find.text("Nike Air Max"), findsOneWidget);
    expect(find.text("Checkout \$240.00"), findsOneWidget);
  });

  testWidgets("the minus button on the last piece removes the item", (
    tester,
  ) async {
    cubits.cart.addToCart(cubits.loaded.productById("p004")!);

    await tester.pumpWidget(cubits.wrap(const CartScreen()));
    await tester.pump();
    await tester.tap(
      find.byKey(ProductQuantityWithAddRemoveButton.removeButtonKey),
    );
    await tester.pump();

    expect(cubits.cart.state.isEmpty, isTrue);
    expect(find.text("Your cart is empty"), findsOneWidget);
  });
}
