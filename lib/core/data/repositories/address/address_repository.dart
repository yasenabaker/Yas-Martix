import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// A user's delivery addresses (course video 51). Every call throws
/// [AppException] only.
abstract class AddressRepository {
  /// The addresses and the id of the selected one (null if none).
  Future<({List<AddressModel> addresses, String? selectedId})> fetch(
    String uid,
  );

  /// Saves the address as the selected one and returns it with its id.
  Future<AddressModel> add(String uid, AddressModel address);

  Future<void> select(String uid, String addressId);

  Future<void> delete(String uid, String addressId);
}

class FirestoreAddressRepository implements AddressRepository {
  final FirebaseFirestore _db;

  FirestoreAddressRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _addresses(String uid) =>
      _db.collection("users").doc(uid).collection("addresses");

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppException.from(error);
    }
  }

  @override
  Future<({List<AddressModel> addresses, String? selectedId})> fetch(
    String uid,
  ) => _guard(() async {
    final snapshot = await _addresses(uid).orderBy("createdAt").get();
    String? selectedId;
    final addresses = [
      for (final doc in snapshot.docs)
        AddressModel.fromJson(doc.id, doc.data()),
    ];
    for (final doc in snapshot.docs) {
      if (doc.data()["selected"] == true) selectedId = doc.id;
    }
    return (addresses: addresses, selectedId: selectedId);
  });

  /// One batch: the new address is selected and the others are not,
  /// so two addresses are never selected at once.
  @override
  Future<AddressModel> add(String uid, AddressModel address) =>
      _guard(() async {
        final selected = await _addresses(
          uid,
        ).where("selected", isEqualTo: true).get();
        final doc = _addresses(uid).doc();
        final batch = _db.batch();
        for (final old in selected.docs) {
          batch.update(old.reference, {"selected": false});
        }
        batch.set(doc, {
          ...address.toJson(),
          "selected": true,
          "createdAt": FieldValue.serverTimestamp(),
        });
        await batch.commit();
        return address.copyWith(id: doc.id);
      });

  @override
  Future<void> select(String uid, String addressId) => _guard(() async {
    final selected = await _addresses(
      uid,
    ).where("selected", isEqualTo: true).get();
    final batch = _db.batch();
    for (final old in selected.docs) {
      if (old.id != addressId) batch.update(old.reference, {"selected": false});
    }
    batch.update(_addresses(uid).doc(addressId), {"selected": true});
    await batch.commit();
  });

  @override
  Future<void> delete(String uid, String addressId) =>
      _guard(() => _addresses(uid).doc(addressId).delete());
}
