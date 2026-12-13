part of 'wishlist_cubit.dart';

class WishlistState {
  final Set<String> productIds;

  const WishlistState({this.productIds = const {}});

  bool isFavorite(String productId) => productIds.contains(productId);
}
