import 'package:yas_martix/admin/core/list/base_list_cubit.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/models/order_stock.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/data/repositories/settings/settings_repository.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';

/// The orders table (course videos 105-107): order, customer, date,
/// items, status, amount; a status filter; price warnings.
class OrdersCubit extends BaseListCubit<OrderModel> {
  final AdminRepository _admin;
  final CrudRepository<ProductModel> _products;
  final CrudRepository<CouponModel> _coupons;
  final SettingsRepository _settings;

  /// Loaded with the orders: names for the table, prices for the check.
  Map<String, CustomerRecord> customers = const {};
  List<ProductModel> products = const [];
  Map<String, CouponModel> coupons = const {};
  StoreSettings settings = const StoreSettings();

  /// Only orders with this status, or all.
  OrderStatus? statusFilter;

  OrdersCubit({
    required AdminRepository adminRepository,
    required CrudRepository<ProductModel> productRepository,
    required CrudRepository<CouponModel> couponRepository,
    required SettingsRepository settingsRepository,
  }) : _admin = adminRepository,
       _products = productRepository,
       _coupons = couponRepository,
       _settings = settingsRepository;

  static const int orderColumn = 0;
  static const int dateColumn = 2;
  static const int amountColumn = 5;

  @override
  Future<List<OrderModel>> fetchItems() async {
    final (orders, customers, products, coupons, settings) = await (
      _admin.fetchAllOrders(),
      _admin.fetchCustomers(),
      _products.fetchAll(),
      _coupons.fetchAll(),
      _settings.fetch(),
    ).wait;
    this.settings = settings;
    this.coupons = {for (final c in coupons) c.code: c};
    this.customers = {for (final c in customers) c.user.id: c};
    this.products = products;
    return orders;
  }

  @override
  Future<void> deleteItem(OrderModel item) => _admin.deleteOrder(item.id);

  @override
  String idOf(OrderModel item) => item.id;

  @override
  bool matchesFilter(OrderModel item) =>
      statusFilter == null || item.status == statusFilter;

  void filterStatus(OrderStatus? status) {
    statusFilter = status;
    refilter();
  }

  int countOf(OrderStatus status) =>
      state.all.where((o) => o.status == status).length;

  /// Matches the order number or the customer's name or email.
  @override
  bool containsSearchQuery(OrderModel item, String query) {
    final customer = customers[item.userId]?.user;
    return item.number.toLowerCase().contains(query) ||
        (customer?.fullName.toLowerCase().contains(query) ?? false) ||
        (customer?.email.toLowerCase().contains(query) ?? false) ||
        item.address.name.toLowerCase().contains(query);
  }

  @override
  Comparable<dynamic>? sortValue(OrderModel item, int column) =>
      switch (column) {
        orderColumn => item.number,
        dateColumn => item.orderDate,
        amountColumn => item.total,
        _ => null,
      };

  String customerName(OrderModel order) {
    final name = customers[order.userId]?.user.fullName ?? "";
    return name.isNotEmpty ? name : order.address.name;
  }

  List<PriceIssue> priceIssues(OrderModel order) => OrderPriceCheck.check(
    order,
    products,
    coupons: coupons,
    settings: settings,
  );

  /// Deleting a confirmed order would lose its pieces for good.
  @override
  Future<String?> deleteBlockedReason(OrderModel item) async =>
      OrderStock.holdsStock(item.status)
      ? "${item.number} is ${item.status.name}. Cancel it first so its "
            "pieces go back to stock."
      : null;
}
