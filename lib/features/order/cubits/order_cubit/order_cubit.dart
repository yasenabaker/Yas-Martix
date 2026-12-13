import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/data/models/cart_item_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';

part 'order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderCubit() : super(const OrderState());

  int _nextNumber = 43562;

  /// Saves the order and returns it. Newest orders are shown first.
  OrderModel placeOrder({
    required List<CartItemModel> items,
    required AddressModel address,
    required PaymentMethod paymentMethod,
    required CheckoutSummary summary,
  }) {
    final order = OrderModel(
      id: "#${_nextNumber++}",
      items: List.unmodifiable(items),
      address: address,
      paymentMethod: paymentMethod,
      subtotal: summary.subtotal,
      shippingFee: summary.shippingFee,
      taxFee: summary.taxFee,
      discount: summary.discount,
      orderDate: DateTime.now(),
    );
    emit(OrderState(orders: [order, ...state.orders]));
    return order;
  }
}
