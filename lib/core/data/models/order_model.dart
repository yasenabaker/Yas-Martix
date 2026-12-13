import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/data/models/cart_item_model.dart';

class OrderModel {
  final String id;
  final List<CartItemModel> items;
  final AddressModel address;
  final PaymentMethod paymentMethod;
  final double subtotal;
  final double shippingFee;
  final double taxFee;
  final double discount;
  final OrderStatus status;
  final DateTime orderDate;

  const OrderModel({
    required this.id,
    required this.items,
    required this.address,
    required this.paymentMethod,
    required this.subtotal,
    required this.shippingFee,
    required this.taxFee,
    this.discount = 0,
    this.status = OrderStatus.processing,
    required this.orderDate,
  });

  double get total => subtotal + shippingFee + taxFee - discount;

  /// Estimated delivery is three days after the order date.
  DateTime get deliveryDate => orderDate.add(const Duration(days: 3));

  int get itemsCount => items.fold(0, (sum, item) => sum + item.quantity);
}
