import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/data/models/order_item_model.dart';

/// A placed order, stored at `orders/{id}` with the customer's `userId`,
/// so the admin panel reads every order from one collection.
class OrderModel {
  final String id;
  final String userId;
  final List<OrderItemModel> items;
  final AddressModel address;
  final PaymentMethod paymentMethod;
  final double subtotal;
  final double shippingFee;
  final double taxFee;
  final double discount;
  final OrderStatus status;
  final DateTime orderDate;

  /// The promo code behind [discount] ("" when none).
  final String couponCode;

  const OrderModel({
    this.id = "",
    this.userId = "",
    required this.items,
    required this.address,
    required this.paymentMethod,
    required this.subtotal,
    required this.shippingFee,
    required this.taxFee,
    this.discount = 0,
    this.status = OrderStatus.pending,
    required this.orderDate,
    this.couponCode = "",
  });

  double get total => subtotal + shippingFee + taxFee - discount;

  OrderModel copyWith({OrderStatus? status, String? couponCode}) => OrderModel(
    id: id,
    userId: userId,
    items: items,
    address: address,
    paymentMethod: paymentMethod,
    subtotal: subtotal,
    shippingFee: shippingFee,
    taxFee: taxFee,
    discount: discount,
    status: status ?? this.status,
    orderDate: orderDate,
    couponCode: couponCode ?? this.couponCode,
  );

  /// Short, readable order number from the document id, e.g. "#C5B94A".
  /// Short id shown to people. Demo orders ("demo-order-007") share their
  /// first letters, so they show their own number instead ("#DEMO-007").
  String get number {
    if (id.isEmpty) return "";
    final demo = _demoId.firstMatch(id);
    if (demo != null) return "#DEMO-${demo.group(1)}";
    return "#${id.substring(0, id.length < 6 ? id.length : 6).toUpperCase()}";
  }

  static final _demoId = RegExp(r"^demo-order-(\d+)$");

  /// Estimated delivery is three days after the order date.
  DateTime get deliveryDate => orderDate.add(const Duration(days: 3));

  int get itemsCount => items.fold(0, (pieces, item) => pieces + item.quantity);

  /// `orderDate` is written by the server clock, not the phone's.
  Map<String, dynamic> toJson() => {
    "userId": userId,
    "items": items.map((item) => item.toJson()).toList(),
    "address": address.toJson(),
    "paymentMethod": paymentMethod.name,
    "subtotal": subtotal,
    "shippingFee": shippingFee,
    "taxFee": taxFee,
    "discount": discount,
    "total": total,
    "status": status.name,
    "orderDate": FieldValue.serverTimestamp(),
    if (couponCode.isNotEmpty) "couponCode": couponCode,
  };

  factory OrderModel.fromJson(String id, Map<String, dynamic> json) {
    double number(String key) => (json[key] as num? ?? 0).toDouble();
    final date = json["orderDate"];
    return OrderModel(
      id: id,
      userId: json["userId"] as String? ?? "",
      items: [
        for (final item in json["items"] as List? ?? const [])
          OrderItemModel.fromJson(item as Map<String, dynamic>),
      ],
      address: AddressModel.fromJson(
        "",
        json["address"] as Map<String, dynamic>? ?? const {},
      ),
      paymentMethod: PaymentMethod.values.firstWhere(
        (method) => method.name == json["paymentMethod"],
        orElse: () => PaymentMethod.values.first,
      ),
      subtotal: number("subtotal"),
      shippingFee: number("shippingFee"),
      taxFee: number("taxFee"),
      discount: number("discount"),
      status: OrderStatus.values.firstWhere(
        (status) => status.name == json["status"],
        orElse: () => OrderStatus.pending,
      ),
      // A just-written order has no server time until it syncs.
      orderDate: date is Timestamp ? date.toDate() : DateTime.now(),
      couponCode: json["couponCode"] as String? ?? "",
    );
  }
}
