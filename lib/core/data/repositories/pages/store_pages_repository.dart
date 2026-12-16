import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yas_martix/core/data/models/store_page.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// `pages/{id}`: everyone reads, only an admin writes (rules).
abstract class StorePagesRepository {
  /// The page, or its default text when the store hasn't saved one.
  Future<StorePage> fetch(String id);
  Future<void> save(StorePage page);
}

class FirestoreStorePagesRepository implements StorePagesRepository {
  final FirebaseFirestore _db;

  FirestoreStorePagesRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  @override
  Future<StorePage> fetch(String id) async {
    try {
      final doc = await _db.collection("pages").doc(id).get();
      final page = StorePage.fromJson(id, doc.data());
      final at = doc.data()?["updatedAt"];
      return at is Timestamp
          ? StorePage(
              id: page.id,
              title: page.title,
              body: page.body,
              updatedAt: at.toDate(),
            )
          : page;
    } catch (error) {
      // Offline or blocked: the default text still lets the page open.
      final fallback = StorePage.defaults[id];
      if (fallback != null) return fallback;
      throw AppException.from(error);
    }
  }

  @override
  Future<void> save(StorePage page) async {
    try {
      await _db.collection("pages").doc(page.id).set({
        ...page.toJson(),
        "updatedAt": FieldValue.serverTimestamp(),
      });
    } catch (error) {
      throw AppException.from(error);
    }
  }
}

/// The default texts only (tests, and before Firebase is set up).
class DefaultStorePagesRepository implements StorePagesRepository {
  const DefaultStorePagesRepository();

  @override
  Future<StorePage> fetch(String id) async => StorePage.fromJson(id, null);

  @override
  Future<void> save(StorePage page) async {}
}
