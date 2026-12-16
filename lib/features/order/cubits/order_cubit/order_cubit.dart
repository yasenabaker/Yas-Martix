import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/data/models/cart_item_model.dart';
import 'package:yas_martix/core/data/models/order_item_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/repositories/order/order_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';
import 'package:yas_martix/core/utils/network/network_info.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';

part 'order_state.dart';

/// The signed-in user's orders, stored in Firestore.
class OrderCubit extends Cubit<OrderState> {
  final OrderRepository _repository;
  final NetworkInfo _network;
  String? _uid;

  OrderCubit({
    required OrderRepository repository,
    required NetworkInfo networkInfo,
  }) : _repository = repository,
       _network = networkInfo,
       super(const OrderState());

  Future<void> attachUser(String uid) async {
    if (_uid == uid) return;
    _uid = uid;
    emit(const OrderState(isLoading: true));
    try {
      final orders = await _repository.fetchUserOrders(uid);
      if (_uid == uid) emit(OrderState(orders: orders));
    } catch (error) {
      if (_uid == uid) {
        emit(OrderState(errorMessage: AppException.from(error).message));
      }
    }
  }

  void detachUser() {
    _uid = null;
    emit(const OrderState());
  }

  /// Saves the order and returns it (newest first in the list), or null
  /// with [OrderState.errorMessage] set when it could not be placed.
  Future<OrderModel?> placeOrder({
    required List<CartItemModel> items,
    required AddressModel address,
    required PaymentMethod paymentMethod,
    required CheckoutSummary summary,
  }) async {
    final uid = _uid;
    if (uid == null || items.isEmpty) return null;
    emit(OrderState(orders: state.orders, isLoading: true));
    try {
      if (!await _network.isConnected()) throw AppException.noInternet;
      final order = await _repository.placeOrder(
        OrderModel(
          userId: uid,
          items: [for (final item in items) OrderItemModel.fromCartItem(item)],
          address: address,
          paymentMethod: paymentMethod,
          subtotal: summary.subtotal,
          shippingFee: summary.shippingFee,
          taxFee: summary.taxFee,
          discount: summary.discount,
          couponCode: summary.couponCode,
          orderDate: DateTime.now(),
        ),
      );
      emit(OrderState(orders: [order, ...state.orders]));
      return order;
    } catch (error) {
      emit(
        OrderState(
          orders: state.orders,
          errorMessage: AppException.from(error).message,
        ),
      );
      return null;
    }
  }
}
