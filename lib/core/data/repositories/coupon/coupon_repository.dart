import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// Looks up one promo code. Customers can read a code they type but can't
/// list the others (security rules: `get` yes, `list` admin only).
abstract class CouponRepository {
  /// The coupon, or null when the code doesn't exist.
  Future<CouponModel?> find(String code);
}

class FirestoreCouponRepository implements CouponRepository {
  final FirebaseFirestore _db;

  FirestoreCouponRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  @override
  Future<CouponModel?> find(String code) async {
    final id = CouponModel.normalize(code);
    if (id.isEmpty || id.contains("/")) return null;
    try {
      final doc = await _db.collection("coupons").doc(id).get();
      return doc.exists ? CouponModel.fromJson(doc.id, doc.data()!) : null;
    } catch (error) {
      throw AppException.from(error);
    }
  }
}

/// The admin's coupons: the code is the document id, so creating one
/// that already exists is refused instead of overwriting it.
class FirestoreCouponAdminRepository implements CrudRepository<CouponModel> {
  final FirebaseFirestore _db;

  FirestoreCouponAdminRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _coupons =>
      _db.collection("coupons");

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppException.from(error);
    }
  }

  @override
  Future<List<CouponModel>> fetchAll() => _guard(() async {
    final snapshot = await _coupons.get();
    return [
      for (final doc in snapshot.docs) CouponModel.fromJson(doc.id, doc.data()),
    ];
  });

  @override
  Future<CouponModel> create(CouponModel item) => _guard(() async {
    final ref = _coupons.doc(item.code);
    await _db.runTransaction((tx) async {
      if ((await tx.get(ref)).exists) {
        throw AppException('The code "${item.code}" already exists.');
      }
      tx.set(ref, {
        ...item.toJson(),
        "createdAt": FieldValue.serverTimestamp(),
      });
    });
    return item.copyWith(createdAt: DateTime.now());
  });

  @override
  Future<void> update(String id, CouponModel item) => _guard(
    () => _coupons.doc(id).update({
      ...item.toJson(),
      "updatedAt": FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> delete(String id) => _guard(() => _coupons.doc(id).delete());
}
