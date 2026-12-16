import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/models/order_stock.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// What the table passes to the details page.
typedef OrderDetailsArgs = ({
  OrderModel order,
  CustomerRecord? customer,
  List<ProductModel> products,
});

class OrderDetailsState {
  final OrderModel order;
  final bool isSaving;
  final String errorMessage;

  /// Set after a status change was saved.
  final bool saved;

  const OrderDetailsState({
    required this.order,
    this.isSaving = false,
    this.errorMessage = "",
    this.saved = false,
  });
}

/// One order (course video 107): its lines, customer and status.
class OrderDetailsCubit extends Cubit<OrderDetailsState> {
  final AdminRepository _admin;
  final CustomerRecord? customer;
  final List<ProductModel> products;

  OrderDetailsCubit({
    required AdminRepository adminRepository,
    required OrderModel order,
    required this.products,
    this.customer,
  }) : _admin = adminRepository,
       super(OrderDetailsState(order: order));

  List<PriceIssue> get priceIssues =>
      OrderPriceCheck.check(state.order, products);

  Future<void> changeStatus(OrderStatus status) async {
    final order = state.order;
    if (status == order.status) return;
    emit(OrderDetailsState(order: order, isSaving: true));
    try {
      final updated = await _admin.updateOrderStatus(order, status);
      emit(OrderDetailsState(order: updated, saved: true));
    } catch (error) {
      emit(
        OrderDetailsState(
          order: order,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }
}
