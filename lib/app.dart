import 'package:flutter/material.dart';
import 'package:yas_martix/core/extensions/responsive_extension.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/app/app_dependencies.dart';
import 'package:yas_martix/core/app/user_data_sync.dart';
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
  /// Repositories and services, created once in main.dart
  /// (tests pass fakes through the same object).
  final AppDependencies dependencies;

  /// First screen. Tests and screenshots can start anywhere.
  final String initialRoute;

  /// Follows the phone setting by default.
  final ThemeMode themeMode;

  const App({
    super.key,
    required this.dependencies,
    this.initialRoute = AppRoutes.onboardingScreens,
    this.themeMode = ThemeMode.system,
  });

  @override
  Widget build(BuildContext context) {
    final deps = dependencies;
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: deps.authRepository),
        RepositoryProvider.value(value: deps.userRepository),
        RepositoryProvider.value(value: deps.shopRepository),
        RepositoryProvider.value(value: deps.networkInfo),
        RepositoryProvider.value(value: deps.localStorage),
        RepositoryProvider.value(value: deps.storePagesRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AuthCubit(
              authRepository: deps.authRepository,
              userRepository: deps.userRepository,
              networkInfo: deps.networkInfo,
              localStorage: deps.localStorage,
            )..restoreSession(),
          ),
          BlocProvider(
            create: (_) => CatalogCubit(deps.shopRepository)..loadCatalog(),
          ),
          BlocProvider(create: (_) => CartCubit(storage: deps.localStorage)),
          BlocProvider(
            create: (_) => WishlistCubit(storage: deps.localStorage),
          ),
          BlocProvider(
            create: (_) => AddressCubit(
              repository: deps.addressRepository,
              networkInfo: deps.networkInfo,
            ),
          ),
          BlocProvider(
            create: (_) =>
                CheckoutCubit(couponRepository: deps.couponRepository),
          ),
          BlocProvider(
            create: (_) => OrderCubit(
              repository: deps.orderRepository,
              networkInfo: deps.networkInfo,
            ),
          ),
          BlocProvider(create: (_) => ReviewsCubit()),
        ],
        child: UserDataSync(
          child: MaterialApp(
            title: "Yas-Martix",
            debugShowCheckedModeBanner: false,
            themeMode: themeMode,
            darkTheme: YAppTheme.darkTheme,
            theme: YAppTheme.lightTheme,
            onGenerateRoute: AppRouter.onGenerateRoute,
            initialRoute: initialRoute,
            // Follow the phone's text size up to a limit the layouts support.
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: Responsive.maxTextScale,
              child: child!,
            ),
          ),
        ),
      ),
    );
  }
}
