import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// Create, read, update and delete for one admin-managed collection
/// (categories, brands, banners, products, coupons). Every call throws
/// [AppException] only.
abstract class CrudRepository<T> {
  Future<List<T>> fetchAll();

  /// Saves a new item and returns it with its id and creation date.
  Future<T> create(T item);

  Future<void> update(String id, T item);

  Future<void> delete(String id);
}

/// One Firestore implementation for every collection, instead of one
/// repository class per page as in the course.
class FirestoreCrudRepository<T> implements CrudRepository<T> {
  final FirebaseFirestore _db;
  final String collection;
  final Map<String, dynamic> Function(T item) toJson;

  /// Builds an item from its document id and data.
  final T Function(String id, Map<String, dynamic> data) fromJson;

  FirestoreCrudRepository({
    FirebaseFirestore? db,
    required this.collection,
    required this.toJson,
    required this.fromJson,
  }) : _db = db ?? FirebaseFirestore.instance;

  Future<R> _guard<R>(Future<R> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppException.from(error);
    }
  }

  @override
  Future<List<T>> fetchAll() => _guard(() async {
    final snapshot = await _db.collection(collection).get();
    return [for (final doc in snapshot.docs) fromJson(doc.id, doc.data())];
  });

  @override
  Future<T> create(T item) => _guard(() async {
    final doc = _db.collection(collection).doc();
    await doc.set({...toJson(item), "createdAt": FieldValue.serverTimestamp()});
    return fromJson(doc.id, {...toJson(item), "createdAt": Timestamp.now()});
  });

  @override
  Future<void> update(String id, T item) => _guard(
    () => _db.collection(collection).doc(id).update({
      ...toJson(item),
      "updatedAt": FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> delete(String id) =>
      _guard(() => _db.collection(collection).doc(id).delete());
}
