import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';

ProductModel _product({
  String id = "p1",
  double price = 100,
  double salePrice = 0,
  int stock = 5,
}) {
  return ProductModel(
    id: id,
    title: "Product $id",
    brandId: "b",
    categoryIds: const ["c"],
    price: price,
    salePrice: salePrice,
    stock: stock,
    images: const ["image.png"],
  );
}

void main() {
  late CartCubit cubit;

  setUp(() => cubit = CartCubit());
  tearDown(() => cubit.close());

  test("starts empty", () {
    expect(cubit.state.isEmpty, isTrue);
    expect(cubit.state.subtotal, 0);
  });

  test("adding the same product and variation merges the quantity", () {
    final product = _product();
    cubit.addToCart(product, color: "Red", size: "M");
    cubit.addToCart(product, color: "Red", size: "M", quantity: 2);

    expect(cubit.state.items.length, 1);
    expect(cubit.state.itemsCount, 3);
  });

  test("a different colour is a separate cart line", () {
    final product = _product();
    cubit.addToCart(product, color: "Red");
    cubit.addToCart(product, color: "Blue");

    expect(cubit.state.items.length, 2);
  });

  test("quantity never goes above the stock", () {
    final product = _product(stock: 2);
    cubit.addToCart(product, quantity: 5);
    cubit.increaseQuantity(cubit.state.items.first.key);

    expect(cubit.state.itemsCount, 2);
  });

  test("out of stock products are not added", () {
    cubit.addToCart(_product(stock: 0));
    expect(cubit.state.isEmpty, isTrue);
  });

  test("decreasing the last piece removes the line", () {
    cubit.addToCart(_product());
    cubit.decreaseQuantity(cubit.state.items.first.key);

    expect(cubit.state.isEmpty, isTrue);
  });

  test("subtotal uses the sale price", () {
    cubit.addToCart(_product(id: "a", price: 100, salePrice: 80), quantity: 2);
    cubit.addToCart(_product(id: "b", price: 50));

    expect(cubit.state.subtotal, 210);
  });

  test("clearCart empties the cart", () {
    cubit.addToCart(_product());
    cubit.clearCart();
    expect(cubit.state.isEmpty, isTrue);
  });
}
