import 'package:yas_martix/admin/core/list/base_list_cubit.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';

/// The coupons table: code, discount, minimum order, expiry, status and
/// how many orders used it. (The course's sidebar has Coupons but never
/// builds the page.)
class CouponsCubit extends BaseListCubit<CouponModel> {
  final CrudRepository<CouponModel> _repository;
  final AdminRepository _admin;

  /// Orders per code.
  Map<String, int> uses = const {};

  CouponsCubit({
    required CrudRepository<CouponModel> repository,
    required AdminRepository adminRepository,
  }) : _repository = repository,
       _admin = adminRepository;

  static const int codeColumn = 0;
  static const int usesColumn = 4;
  static const int expiresColumn = 3;

  @override
  Future<List<CouponModel>> fetchItems() async {
    final (coupons, orders) = await (
      _repository.fetchAll(),
      _admin.fetchAllOrders(),
    ).wait;
    final counts = <String, int>{};
    for (final order in orders) {
      if (order.couponCode.isEmpty) continue;
      counts[order.couponCode] = (counts[order.couponCode] ?? 0) + 1;
    }
    uses = counts;
    return coupons;
  }

  @override
  Future<void> deleteItem(CouponModel item) => _repository.delete(item.code);

  @override
  String idOf(CouponModel item) => item.code;

  @override
  bool containsSearchQuery(CouponModel item, String query) =>
      item.code.toLowerCase().contains(query);

  @override
  Comparable<dynamic>? sortValue(CouponModel item, int column) =>
      switch (column) {
        codeColumn => item.code,
        expiresColumn => item.expiresAt ?? DateTime(9999),
        usesColumn => uses[item.code] ?? 0,
        _ => null,
      };
}
