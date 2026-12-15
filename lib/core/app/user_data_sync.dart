import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/order/cubits/order_cubit/order_cubit.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';
import 'package:yas_martix/features/wishlist/cubits/wishlist_cubit/wishlist_cubit.dart';

/// Loads the signed-in user's own cart, wishlist, addresses and orders
/// (cart and wishlist once the catalogue is ready too), and clears them
/// all on sign-out.
class UserDataSync extends StatelessWidget {
  final Widget child;

  const UserDataSync({super.key, required this.child});

  static void _sync(BuildContext context) {
    final auth = context.read<AuthCubit>().state;
    final catalog = context.read<CatalogCubit>().state;
    final cart = context.read<CartCubit>();
    final wishlist = context.read<WishlistCubit>();
    final addresses = context.read<AddressCubit>();
    final orders = context.read<OrderCubit>();

    final uid = auth.isLoggedIn ? auth.user?.id : null;
    if (uid == null || uid.isEmpty) {
      cart.detachUser();
      wishlist.detachUser();
      addresses.detachUser();
      orders.detachUser();
      return;
    }
    // Addresses and orders do not need the catalogue.
    addresses.attachUser(uid);
    orders.attachUser(uid);
    if (catalog is! CatalogLoaded) return;
    cart.attachUser(uid, catalog.products);
    wishlist
        .attachUser(uid)
        .then(
          (_) => wishlist.keepOnly({
            for (final product in catalog.products) product.id,
          }),
        );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (previous, current) =>
              previous.isLoggedIn != current.isLoggedIn ||
              previous.user?.id != current.user?.id,
          listener: (context, _) => _sync(context),
        ),
        BlocListener<CatalogCubit, CatalogState>(
          listenWhen: (_, current) => current is CatalogLoaded,
          listener: (context, _) => _sync(context),
        ),
      ],
      child: child,
    );
  }
}
