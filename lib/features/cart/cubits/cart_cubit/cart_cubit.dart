import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';
import 'package:yas_martix/core/data/models/cart_item_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';

part 'cart_state.dart';

/// The cart, saved on the device per user (course video 52) and saved
/// again after every change.
class CartCubit extends Cubit<CartState> {
  static const String storageName = "cart";

  final AppLocalStorage? _storage;
  String? _uid;

  CartCubit({AppLocalStorage? storage})
    : _storage = storage,
      super(const CartState());

  /// Restores the signed-in user's cart against the current [catalog]:
  /// removed products are dropped and quantities are capped to the stock.
  Future<void> attachUser(String uid, List<ProductModel> catalog) async {
    if (_uid == uid) return;
    _uid = uid;
    final raw = await _storage?.readUserValue(uid, storageName);
    if (_uid != uid) return;
    final byId = {for (final product in catalog) product.id: product};
    final items = <CartItemModel>[];
    for (final entry in raw == null ? const [] : jsonDecode(raw) as List) {
      final json = entry as Map<String, dynamic>;
      final product = byId[json["productId"]];
      if (product == null || !product.isPublished) continue;
      final item = CartItemModel(
        product: product,
        color: json["color"] as String?,
        size: json["size"] as String?,
      );
      final quantity = _limit(item, json["quantity"] as int? ?? 0);
      if (quantity <= 0) continue;
      items.add(item.copyWith(quantity: quantity));
    }
    emit(CartState(items: items));
  }

  /// Signed out: empty the cart in memory (it stays saved for later).
  void detachUser() {
    _uid = null;
    super.emit(const CartState());
  }

  /// Every change is saved for the current user.
  @override
  void emit(CartState state) {
    super.emit(state);
    final uid = _uid;
    if (uid == null || _storage == null) return;
    _storage.writeUserValue(
      uid,
      storageName,
      jsonEncode(state.items.map((item) => item.toJson()).toList()),
    );
  }

  /// Adds the product, or increases the quantity if the same
  /// product with the same colour and size is already in the cart.
  /// The quantity never goes above the available stock.
  void addToCart(
    ProductModel product, {
    String? color,
    String? size,
    int quantity = 1,
  }) {
    if (product.stockFor(color, size) <= 0 || quantity <= 0) return;

    final newItem = CartItemModel(
      product: product,
      color: color,
      size: size,
      quantity: quantity,
    );
    final items = [...state.items];
    final index = items.indexWhere((item) => item.key == newItem.key);

    if (index == -1) {
      items.add(newItem.copyWith(quantity: _limit(newItem, quantity)));
    } else {
      final total = items[index].quantity + quantity;
      items[index] = items[index].copyWith(quantity: _limit(newItem, total));
    }
    emit(CartState(items: items));
  }

  void increaseQuantity(String key) {
    final items = state.items.map((item) {
      if (item.key != key) return item;
      return item.copyWith(quantity: _limit(item, item.quantity + 1));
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

  /// Never more than the stock of that colour and size.
  int _limit(CartItemModel item, int quantity) =>
      quantity > item.stock ? item.stock : quantity;
}
