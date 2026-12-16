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

  /// A variation may have its own price.
  double get unitPrice => product.finalPriceFor(color, size);

  int get stock => product.stockFor(color, size);

  double get totalPrice => unitPrice * quantity;

  /// Saved without the product: it is looked up again in the catalogue,
  /// so prices and stock are always current.
  Map<String, dynamic> toJson() => {
    "productId": product.id,
    "color": color,
    "size": size,
    "quantity": quantity,
  };

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      product: product,
      color: color,
      size: size,
      quantity: quantity ?? this.quantity,
    );
  }
}
