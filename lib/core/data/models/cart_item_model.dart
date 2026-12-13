import 'package:yas_martix/core/data/models/product_model.dart';

class CartItemModel {
  final ProductModel product;
  final String? color;
  final String? size;
  final int quantity;

  const CartItemModel({
    required this.product,
    this.color,
    this.size,
    this.quantity = 1,
  });

  /// Same product with a different colour or size is a different cart line.
  String get key => "${product.id}|${color ?? ""}|${size ?? ""}";

  double get totalPrice => product.finalPrice * quantity;

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      product: product,
      color: color,
      size: size,
      quantity: quantity ?? this.quantity,
    );
  }
}
