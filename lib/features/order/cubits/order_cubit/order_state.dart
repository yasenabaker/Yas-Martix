part of 'order_cubit.dart';

class OrderState {
  final List<OrderModel> orders;
  final bool isLoading;
  final String errorMessage;

  const OrderState({
    this.orders = const [],
    this.isLoading = false,
    this.errorMessage = "",
  });
}
