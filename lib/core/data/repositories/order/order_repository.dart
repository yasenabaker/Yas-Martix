import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// Orders (course video 53). Every call throws [AppException] only.
abstract class OrderRepository {
  /// The user's orders, newest first.
  Future<List<OrderModel>> fetchUserOrders(String uid);

  /// Saves the order and returns it with its id.
  Future<OrderModel> placeOrder(OrderModel order);
}

/// The course keeps orders under `users/{uid}/orders`. Here they live in
/// one top-level `orders` collection with a `userId`, so the admin panel
/// lists, sorts and counts every order with one query, and the security
/// rules still show each customer only their own.
class FirestoreOrderRepository implements OrderRepository {
  static const String collection = "orders";

  final FirebaseFirestore _db;

  FirestoreOrderRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppException.from(error);
    }
  }

  /// Sorted on the device: a customer has few orders, and this avoids a
  /// composite index.
  @override
  Future<List<OrderModel>> fetchUserOrders(String uid) => _guard(() async {
    final snapshot = await _db
        .collection(collection)
        .where("userId", isEqualTo: uid)
        .get();
    return [
      for (final doc in snapshot.docs) OrderModel.fromJson(doc.id, doc.data()),
    ]..sort((a, b) => b.orderDate.compareTo(a.orderDate));
  });

  /// The security rules re-check the fees, the promo code and the
  /// account; a refusal means one of them changed since the cart was
  /// opened (or the email isn't verified), so say that instead of a
  /// bare "no permission".
  static const AppException refused = AppException(
    "The order wasn't accepted: the store's prices, fees or promo code "
    "changed, or your email isn't verified yet. Refresh and try again.",
    code: "order-refused",
  );

  @override
  Future<OrderModel> placeOrder(OrderModel order) async {
    try {
      final doc = _db.collection(collection).doc();
      await doc.set(order.toJson());
      return OrderModel.fromJson(doc.id, {
        ...order.toJson(),
        "orderDate": Timestamp.now(),
      });
    } on FirebaseException catch (error) {
      if (error.code == "permission-denied") throw refused;
      throw AppException.from(error);
    } catch (error) {
      throw AppException.from(error);
    }
  }
}
