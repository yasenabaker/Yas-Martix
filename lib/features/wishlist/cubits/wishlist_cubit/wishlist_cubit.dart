import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';

part 'wishlist_state.dart';

/// Favourite products, saved on the device per user (course video 49),
/// so two accounts on one phone never share a wishlist.
class WishlistCubit extends Cubit<WishlistState> {
  static const String storageName = "wishlist";

  final AppLocalStorage? _storage;
  String? _uid;

  WishlistCubit({AppLocalStorage? storage})
    : _storage = storage,
      super(const WishlistState());

  /// Loads the signed-in user's wishlist. Calling it again for the same
  /// user does nothing.
  Future<void> attachUser(String uid) async {
    if (_uid == uid) return;
    _uid = uid;
    final raw = await _storage?.readUserValue(uid, storageName);
    final ids = raw == null
        ? <String>{}
        : (jsonDecode(raw) as List).cast<String>().toSet();
    if (_uid == uid) emit(WishlistState(productIds: ids));
  }

  /// Signed out: forget the items in memory (they stay saved for later).
  void detachUser() {
    _uid = null;
    emit(const WishlistState());
  }

  void toggleFavorite(String productId) {
    final ids = {...state.productIds};
    if (!ids.remove(productId)) ids.add(productId);
    emit(WishlistState(productIds: ids));
    _save();
  }

  /// Drops favourites whose product no longer exists in the catalogue.
  void keepOnly(Set<String> existingProductIds) {
    final ids = state.productIds.intersection(existingProductIds);
    if (ids.length != state.productIds.length) {
      emit(WishlistState(productIds: ids));
      _save();
    }
  }

  void _save() {
    final uid = _uid;
    if (uid == null || _storage == null) return;
    _storage.writeUserValue(
      uid,
      storageName,
      jsonEncode([...state.productIds]),
    );
  }
}
