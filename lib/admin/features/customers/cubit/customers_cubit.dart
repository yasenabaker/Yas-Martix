import 'package:yas_martix/admin/core/list/base_list_cubit.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';

/// The customers table (course videos 108-109): name, email, phone,
/// orders, spent, registered.
///
/// The course deletes the customer's Firestore profile, which leaves their
/// sign-in account alive and their orders without a name. Accounts are
/// removed by the customer in the app (or in the Firebase console), so
/// this table has no delete.
class CustomersCubit extends BaseListCubit<CustomerRecord> {
  final AdminRepository _admin;

  /// Every order, grouped by customer id.
  Map<String, List<OrderModel>> ordersByCustomer = const {};

  CustomersCubit({required AdminRepository adminRepository})
    : _admin = adminRepository;

  static const int nameColumn = 0;
  static const int ordersColumn = 3;
  static const int spentColumn = 4;
  static const int dateColumn = 5;

  @override
  Future<List<CustomerRecord>> fetchItems() async {
    final (customers, orders) = await (
      _admin.fetchCustomers(),
      _admin.fetchAllOrders(),
    ).wait;
    final grouped = <String, List<OrderModel>>{};
    for (final order in orders) {
      grouped.putIfAbsent(order.userId, () => []).add(order);
    }
    ordersByCustomer = grouped;
    return customers;
  }

  @override
  Future<void> deleteItem(CustomerRecord item) =>
      throw UnsupportedError("Customers are not deleted here");

  @override
  String idOf(CustomerRecord item) => item.user.id;

  @override
  bool containsSearchQuery(CustomerRecord item, String query) =>
      item.user.fullName.toLowerCase().contains(query) ||
      item.user.email.toLowerCase().contains(query) ||
      item.user.phoneNumber.contains(query);

  List<OrderModel> ordersOf(CustomerRecord item) =>
      ordersByCustomer[item.user.id] ?? const [];

  /// Money spent on orders that were not cancelled.
  double spentBy(CustomerRecord item) => ordersOf(item)
      .where((o) => o.status != OrderStatus.cancelled)
      .fold(0, (sum, o) => sum + o.total);

  @override
  Comparable<dynamic>? sortValue(CustomerRecord item, int column) =>
      switch (column) {
        nameColumn => item.user.fullName.toLowerCase(),
        ordersColumn => ordersOf(item).length,
        spentColumn => spentBy(item),
        dateColumn => item.registeredAt ?? DateTime(2000),
        _ => null,
      };
}
