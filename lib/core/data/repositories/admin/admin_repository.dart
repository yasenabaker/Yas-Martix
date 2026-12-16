import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/models/order_stock.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// A customer as the admin panel sees them.
class CustomerRecord {
  final UserModel user;
  final DateTime? registeredAt;

  const CustomerRecord({required this.user, this.registeredAt});
}

/// The admin panel's door to Firestore. The security rules allow these
/// calls only for a user whose profile has `role: "admin"`.
abstract class AdminRepository {
  Future<bool> isAdmin(String uid);

  /// Every order, newest first.
  Future<List<OrderModel>> fetchAllOrders();

  /// Every customer (admins are not customers).
  Future<List<CustomerRecord>> fetchCustomers();

  Future<int> countProducts();

  /// Products listed under the category (a category in use is not deleted).
  Future<int> countProductsInCategory(String categoryId);

  /// Products of the brand (a brand in use is not deleted).
  Future<int> countProductsOfBrand(String brandId);

  /// Writes the bundled sample catalogue to Firestore.
  Future<void> importCatalog(CatalogData catalog);

  /// Moves [order] to [status] and, in the same transaction, takes its
  /// pieces from stock or puts them back ([OrderStock]). Returns the
  /// updated order; throws (changing nothing) when stock is short.
  Future<OrderModel> updateOrderStatus(OrderModel order, OrderStatus status);

  Future<void> deleteOrder(String id);
}

class FirestoreAdminRepository implements AdminRepository {
  final FirebaseFirestore _db;

  FirestoreAdminRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppException.from(error);
    }
  }

  @override
  Future<bool> isAdmin(String uid) => _guard(() async {
    final doc = await _db.collection("users").doc(uid).get();
    return doc.data()?["role"] == "admin";
  });

  @override
  Future<List<OrderModel>> fetchAllOrders() => _guard(() async {
    final snapshot = await _db
        .collection("orders")
        .orderBy("orderDate", descending: true)
        .get();
    return [
      for (final doc in snapshot.docs) OrderModel.fromJson(doc.id, doc.data()),
    ];
  });

  @override
  Future<List<CustomerRecord>> fetchCustomers() => _guard(() async {
    final snapshot = await _db.collection("users").get();
    return [
      for (final doc in snapshot.docs)
        if (doc.data()["role"] != "admin")
          CustomerRecord(
            user: UserModel.fromJson(doc.id, doc.data()),
            registeredAt: (doc.data()["createdAt"] as Timestamp?)?.toDate(),
          ),
    ];
  });

  @override
  Future<int> countProducts() => _guard(() async {
    final result = await _db.collection("products").count().get();
    return result.count ?? 0;
  });

  @override
  Future<int> countProductsInCategory(String categoryId) => _guard(() async {
    final result = await _db
        .collection("products")
        .where("categoryIds", arrayContains: categoryId)
        .count()
        .get();
    return result.count ?? 0;
  });

  @override
  Future<int> countProductsOfBrand(String brandId) => _guard(() async {
    final result = await _db
        .collection("products")
        .where("brandId", isEqualTo: brandId)
        .count()
        .get();
    return result.count ?? 0;
  });

  /// The sample brands have no categories: take them from their products.
  static List<String> _brandCategories(CatalogData catalog, String brandId) => {
    for (final p in catalog.products)
      if (p.brandId == brandId) ...p.categoryIds,
  }.toList()..sort();

  /// Batches of up to 450 writes (Firestore allows 500 per batch).
  @override
  Future<void> importCatalog(CatalogData catalog) => _guard(() async {
    final writes =
        <(DocumentReference<Map<String, dynamic>>, Map<String, dynamic>)>[
          for (final c in catalog.categories)
            (
              _db.collection("categories").doc(c.id),
              {...c.toJson(), "createdAt": FieldValue.serverTimestamp()},
            ),
          for (final b in catalog.brands)
            (
              _db.collection("brands").doc(b.id),
              {
                ...b
                    .copyWith(categoryIds: _brandCategories(catalog, b.id))
                    .toJson(),
                "createdAt": FieldValue.serverTimestamp(),
              },
            ),
          for (final p in catalog.products)
            (
              _db.collection("products").doc(p.id),
              {...p.toJson(), "createdAt": FieldValue.serverTimestamp()},
            ),
        ];
    for (var i = 0; i < writes.length; i += 450) {
      final batch = _db.batch();
      for (final (ref, data) in writes.skip(i).take(450)) {
        batch.set(ref, data);
      }
      await batch.commit();
    }
  });

  @override
  Future<OrderModel> updateOrderStatus(
    OrderModel order,
    OrderStatus status,
  ) => _guard(() async {
    final orderRef = _db.collection("orders").doc(order.id);
    await _db.runTransaction((tx) async {
      // Read the order again: another admin may have changed it.
      final current = OrderModel.fromJson(
        order.id,
        (await tx.get(orderRef)).data() ?? const {},
      );
      final sign = OrderStock.direction(current.status, status);
      final updates = <DocumentReference<Map<String, dynamic>>, ProductModel>{};
      if (sign != 0) {
        for (final id in {for (final i in current.items) i.productId}) {
          final ref = _db.collection("products").doc(id);
          final snap = await tx.get(ref);
          if (!snap.exists) {
            // A deleted product has no stock to change.
            continue;
          }
          final product = ProductModel.fromJson({...snap.data()!, "id": id});
          updates[ref] = OrderStock.apply(product, current.items, sign);
        }
      }
      // Merge keeps createdAt and fills fields older documents lack.
      for (final MapEntry(key: ref, value: product) in updates.entries) {
        tx.set(ref, {
          ...product.toJson(),
          "updatedAt": FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      tx.update(orderRef, {"status": status.name});
    });
    return order.copyWith(status: status);
  });

  @override
  Future<void> deleteOrder(String id) =>
      _guard(() => _db.collection("orders").doc(id).delete());
}
