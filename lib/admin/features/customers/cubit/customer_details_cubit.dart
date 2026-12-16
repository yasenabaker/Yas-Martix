import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/admin/features/orders/cubit/order_details_cubit.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';
import 'package:yas_martix/core/data/repositories/settings/settings_repository.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/repositories/address/address_repository.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

typedef CustomerDetailsArgs = ({
  CustomerRecord customer,
  List<OrderModel> orders,
});

class CustomerDetailsState {
  final bool isLoading;
  final List<AddressModel> addresses;
  final String? selectedAddressId;
  final String errorMessage;

  const CustomerDetailsState({
    this.isLoading = true,
    this.addresses = const [],
    this.selectedAddressId,
    this.errorMessage = "",
  });
}

/// One customer (course video 109): profile, addresses and orders.
class CustomerDetailsCubit extends Cubit<CustomerDetailsState> {
  final AddressRepository _addresses;
  final CrudRepository<ProductModel> _products;
  final CrudRepository<CouponModel> _coupons;
  final SettingsRepository _settings;
  final CustomerRecord customer;
  final List<OrderModel> orders;

  CustomerDetailsCubit({
    required AddressRepository addressRepository,
    required CrudRepository<ProductModel> productRepository,
    required CrudRepository<CouponModel> couponRepository,
    required SettingsRepository settingsRepository,
    required this.customer,
    required this.orders,
  }) : _addresses = addressRepository,
       _products = productRepository,
       _coupons = couponRepository,
       _settings = settingsRepository,
       super(const CustomerDetailsState());

  /// Orders not cancelled: what the customer really spent.
  Iterable<OrderModel> get _live =>
      orders.where((o) => o.status != OrderStatus.cancelled);

  double get totalSpent => _live.fold(0.0, (sum, o) => sum + o.total);

  double get averageOrderValue => _live.isEmpty ? 0 : totalSpent / _live.length;

  OrderModel? get lastOrder => orders.isEmpty
      ? null
      : orders.reduce((a, b) => a.orderDate.isAfter(b.orderDate) ? a : b);

  /// What the order page needs to check prices. Read once, when the
  /// first order is opened, not when the customer page opens.
  Future<OrderDetailsArgs> detailsOf(OrderModel order) async {
    final (products, coupons, settings) = await (_extras ??= (
      _products.fetchAll(),
      _coupons.fetchAll(),
      _settings.fetch(),
    ).wait);
    return (
      order: order,
      customer: customer,
      products: products,
      coupons: {for (final c in coupons) c.code: c},
      settings: settings,
    );
  }

  Future<(List<ProductModel>, List<CouponModel>, StoreSettings)>? _extras;

  Future<void> load() async {
    try {
      final result = await _addresses.fetch(customer.user.id);
      emit(
        CustomerDetailsState(
          isLoading: false,
          addresses: result.addresses,
          selectedAddressId: result.selectedId,
        ),
      );
    } catch (error) {
      emit(
        CustomerDetailsState(
          isLoading: false,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }
}
