import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// `settings/store`: everyone reads it (the app needs tax and shipping),
/// only an admin writes it.
abstract class SettingsRepository {
  Future<StoreSettings> fetch();
  Future<void> save(StoreSettings settings);
}

class FirestoreSettingsRepository implements SettingsRepository {
  final FirebaseFirestore _db;

  FirestoreSettingsRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _db.collection("settings").doc("store");

  @override
  Future<StoreSettings> fetch() async {
    try {
      return StoreSettings.fromJson((await _doc.get()).data());
    } catch (error) {
      throw AppException.from(error);
    }
  }

  @override
  Future<void> save(StoreSettings settings) async {
    try {
      await _doc.set({
        ...settings.toJson(),
        "updatedAt": FieldValue.serverTimestamp(),
      });
    } catch (error) {
      throw AppException.from(error);
    }
  }
}
