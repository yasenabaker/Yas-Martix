import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/repositories/local_shop_repository.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';
import 'package:yas_martix/core/theme/app_theme.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/product_details/cubits/reviews_cubit/reviews_cubit.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';
import 'package:yas_martix/features/wishlist/cubits/wishlist_cubit/wishlist_cubit.dart';

import '../helpers/fake_backend.dart';

/// Reads the real catalogue file from disk (no asset bundle needed in tests).
class FakeShopRepository implements ShopRepository {
  @override
  Future<CatalogData> fetchCatalog() async => LocalShopRepository.parseCatalog(
    File("assets/data/catalog.json").readAsStringSync(),
  );
}

/// Loaded cubits shared by the widget tests.
class TestCubits {
  final CatalogCubit catalog = CatalogCubit(FakeShopRepository());
  final CartCubit cart = CartCubit();
  final WishlistCubit wishlist = WishlistCubit();
  final AuthCubit auth = AuthCubit(
    authRepository: FakeAuthRepository(signedIn: true),
    userRepository: FakeUserRepository(),
    networkInfo: FakeNetworkInfo(),
    localStorage: AppLocalStorage(),
  );
  final ReviewsCubit reviews = ReviewsCubit();

  Future<void> load() async {
    await auth.restoreSession();
    await catalog.loadCatalog();
  }

  CatalogLoaded get loaded => catalog.state as CatalogLoaded;

  /// Wraps [child] in the providers and theme the app uses.
  Widget wrap(Widget child) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: catalog),
        BlocProvider.value(value: cart),
        BlocProvider.value(value: wishlist),
        BlocProvider.value(value: auth),
        BlocProvider.value(value: reviews),
      ],
      child: MaterialApp(
        theme: YAppTheme.lightTheme,
        home: Scaffold(body: child),
      ),
    );
  }

  void dispose() {
    catalog.close();
    cart.close();
    wishlist.close();
    auth.close();
    reviews.close();
  }
}
