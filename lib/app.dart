import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/repositories/local_shop_repository.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';
import 'package:yas_martix/core/navigation/app_router.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/core/theme/app_theme.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/order/cubits/order_cubit/order_cubit.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';
import 'package:yas_martix/features/product_details/cubits/reviews_cubit/reviews_cubit.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';
import 'package:yas_martix/features/wishlist/cubits/wishlist_cubit/wishlist_cubit.dart';

class App extends StatelessWidget {
  /// Swap this for a Firebase or REST implementation of [ShopRepository]
  /// and the rest of the app keeps working as it is.
  final ShopRepository shopRepository;

  App({super.key, ShopRepository? shopRepository})
    : shopRepository = shopRepository ?? LocalShopRepository();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(
          create: (_) => CatalogCubit(shopRepository)..loadCatalog(),
        ),
        BlocProvider(create: (_) => CartCubit()),
        BlocProvider(create: (_) => WishlistCubit()),
        BlocProvider(create: (_) => AddressCubit()),
        BlocProvider(create: (_) => CheckoutCubit()),
        BlocProvider(create: (_) => OrderCubit()),
        BlocProvider(create: (_) => ReviewsCubit()),
      ],
      child: MaterialApp(
        title: "Yas-Martix",
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        darkTheme: YAppTheme.darkTheme,
        theme: YAppTheme.lightTheme,
        onGenerateRoute: AppRouter.onGenerateRoute,
        initialRoute: AppRoutes.onboardingScreens,
      ),
    );
  }
}
