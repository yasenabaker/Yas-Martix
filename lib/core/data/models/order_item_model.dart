import 'package:yas_martix/core/data/models/cart_item_model.dart';

/// One line of a placed order: a copy of the product at the moment of
/// purchase, so later price or name changes never alter an old order.
class OrderItemModel {
  final String productId;
  final String title;
  final String image;
  final String brandId;
  final String? color;
  final String? size;
  final int quantity;
  final double unitPrice;

  const OrderItemModel({
    required this.productId,
    required this.title,
    required this.image,
    required this.brandId,
    this.color,
    this.size,
    required this.quantity,
    required this.unitPrice,
  });

  factory OrderItemModel.fromCartItem(CartItemModel item) => OrderItemModel(
    productId: item.product.id,
    title: item.product.title,
    image: item.product.thumbnail,
    brandId: item.product.brandId,
    color: item.color,
    size: item.size,
    quantity: item.quantity,
    unitPrice: item.product.finalPrice,
  );

  double get totalPrice => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
    "productId": productId,
    "title": title,
    "image": image,
    "brandId": brandId,
    "color": color,
    "size": size,
    "quantity": quantity,
    "unitPrice": unitPrice,
  };

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
    productId: json["productId"] as String? ?? "",
    title: json["title"] as String? ?? "",
    image: json["image"] as String? ?? "",
    brandId: json["brandId"] as String? ?? "",
    color: json["color"] as String?,
    size: json["size"] as String?,
    quantity: (json["quantity"] as num? ?? 0).toInt(),
    unitPrice: (json["unitPrice"] as num? ?? 0).toDouble(),
  );
}
