import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/cart_item_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  /// Adds the product, or increases the quantity if the same
  /// product with the same colour and size is already in the cart.
  /// The quantity never goes above the available stock.
  void addToCart(
    ProductModel product, {
    String? color,
    String? size,
    int quantity = 1,
  }) {
    if (!product.inStock || quantity <= 0) return;

    final newItem = CartItemModel(
      product: product,
      color: color,
      size: size,
      quantity: quantity,
    );
    final items = [...state.items];
    final index = items.indexWhere((item) => item.key == newItem.key);

    if (index == -1) {
      items.add(newItem.copyWith(quantity: _limit(product, quantity)));
    } else {
      final total = items[index].quantity + quantity;
      items[index] = items[index].copyWith(quantity: _limit(product, total));
    }
    emit(CartState(items: items));
  }

  void increaseQuantity(String key) {
    final items = state.items.map((item) {
      if (item.key != key) return item;
      return item.copyWith(quantity: _limit(item.product, item.quantity + 1));
    }).toList();
    emit(CartState(items: items));
  }

  /// Removes the line when the quantity reaches zero.
  void decreaseQuantity(String key) {
    final items = <CartItemModel>[];
    for (final item in state.items) {
      if (item.key != key) {
        items.add(item);
      } else if (item.quantity > 1) {
        items.add(item.copyWith(quantity: item.quantity - 1));
      }
    }
    emit(CartState(items: items));
  }

  void removeItem(String key) {
    emit(
      CartState(items: state.items.where((item) => item.key != key).toList()),
    );
  }

  void clearCart() => emit(const CartState());

  int _limit(ProductModel product, int quantity) =>
      quantity > product.stock ? product.stock : quantity;
}
