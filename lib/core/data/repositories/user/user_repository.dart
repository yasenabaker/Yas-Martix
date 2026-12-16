import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// The only door to the `users` collection. Every call throws
/// [AppException] only.
abstract class UserRepository {
  Future<void> saveUser(UserModel user);

  /// Returns null when the profile document does not exist yet.
  Future<UserModel?> fetchUser(String uid);

  /// Updates only the given profile fields (e.g. `{"phoneNumber": "..."}`).
  Future<void> updateFields(String uid, Map<String, String> fields);

  Future<void> deleteUser(String uid);
}

class FirestoreUserRepository implements UserRepository {
  static const String collection = "users";

  /// Fields a customer may change. `email` follows the auth account and
  /// `role` belongs to the admin, so neither can be updated from here.
  static const Set<String> editableFields = {
    "firstName",
    "lastName",
    "userName",
    "phoneNumber",
    "profilePicture",
  };

  final FirebaseFirestore _db;

  FirestoreUserRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection(collection).doc(uid);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppException.from(error);
    }
  }

  @override
  Future<void> saveUser(UserModel user) => _guard(
    () => _doc(
      user.id,
    ).set({...user.toJson(), "createdAt": FieldValue.serverTimestamp()}),
  );

  @override
  Future<UserModel?> fetchUser(String uid) => _guard(() async {
    final snapshot = await _doc(uid).get();
    final data = snapshot.data();
    return data == null ? null : UserModel.fromJson(snapshot.id, data);
  });

  @override
  Future<void> updateFields(String uid, Map<String, String> fields) {
    final unknown = fields.keys.where((key) => !editableFields.contains(key));
    if (unknown.isNotEmpty) {
      throw ArgumentError(
        "Fields that cannot be edited: ${unknown.join(", ")}",
      );
    }
    return _guard(
      () => _doc(uid).update({
        for (final entry in fields.entries) entry.key: entry.value.trim(),
      }),
    );
  }

  @override
  Future<void> deleteUser(String uid) => _guard(() => _doc(uid).delete());
}
