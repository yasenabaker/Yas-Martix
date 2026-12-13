part of 'cart_cubit.dart';

class CartState {
  final List<CartItemModel> items;

  const CartState({this.items = const []});

  bool get isEmpty => items.isEmpty;

  /// Total number of pieces, used by the cart badge.
  int get itemsCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);

  int quantityOf(String key) {
    for (final item in items) {
      if (item.key == key) return item.quantity;
    }
    return 0;
  }
}
