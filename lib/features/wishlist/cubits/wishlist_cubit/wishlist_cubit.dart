import 'package:flutter_bloc/flutter_bloc.dart';

part 'wishlist_state.dart';

class WishlistCubit extends Cubit<WishlistState> {
  WishlistCubit() : super(const WishlistState());

  void toggleFavorite(String productId) {
    final ids = {...state.productIds};
    if (!ids.remove(productId)) ids.add(productId);
    emit(WishlistState(productIds: ids));
  }
}
