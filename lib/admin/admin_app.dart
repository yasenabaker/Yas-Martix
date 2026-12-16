import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/admin/admin_dependencies.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_loader.dart';
import 'package:yas_martix/admin/features/auth/cubit/admin_auth_cubit.dart';
import 'package:yas_martix/admin/features/auth/presentation/admin_login_screen.dart';
import 'package:yas_martix/admin/features/banners/cubit/banner_form_cubit.dart';
import 'package:yas_martix/admin/features/banners/cubit/banners_cubit.dart';
import 'package:yas_martix/admin/features/banners/presentation/screens/banner_form_screen.dart';
import 'package:yas_martix/admin/features/banners/presentation/screens/banners_screen.dart';
import 'package:yas_martix/admin/features/brands/cubit/brand_form_cubit.dart';
import 'package:yas_martix/admin/features/brands/cubit/brands_cubit.dart';
import 'package:yas_martix/admin/features/brands/presentation/screens/brand_form_screen.dart';
import 'package:yas_martix/admin/features/brands/presentation/screens/brands_screen.dart';
import 'package:yas_martix/admin/features/categories/cubit/categories_cubit.dart';
import 'package:yas_martix/admin/features/categories/cubit/category_form_cubit.dart';
import 'package:yas_martix/admin/features/categories/presentation/screens/categories_screen.dart';
import 'package:yas_martix/admin/features/categories/presentation/screens/category_form_screen.dart';
import 'package:yas_martix/admin/features/coupons/cubit/coupon_form_cubit.dart';
import 'package:yas_martix/admin/features/coupons/cubit/coupons_cubit.dart';
import 'package:yas_martix/admin/features/coupons/presentation/screens/coupon_form_screen.dart';
import 'package:yas_martix/admin/features/coupons/presentation/screens/coupons_screen.dart';
import 'package:yas_martix/admin/features/customers/cubit/customer_details_cubit.dart';
import 'package:yas_martix/admin/features/customers/cubit/customers_cubit.dart';
import 'package:yas_martix/admin/features/customers/presentation/screens/customer_details_screen.dart';
import 'package:yas_martix/admin/features/customers/presentation/screens/customers_screen.dart';
import 'package:yas_martix/admin/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:yas_martix/admin/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:yas_martix/admin/features/orders/cubit/order_details_cubit.dart';
import 'package:yas_martix/admin/features/orders/cubit/orders_cubit.dart';
import 'package:yas_martix/admin/features/orders/presentation/screens/order_details_screen.dart';
import 'package:yas_martix/admin/features/orders/presentation/screens/orders_screen.dart';
import 'package:yas_martix/admin/features/products/cubit/product_form_cubit.dart';
import 'package:yas_martix/admin/features/profile/cubit/profile_cubit.dart';
import 'package:yas_martix/admin/features/profile/presentation/profile_screen.dart';
import 'package:yas_martix/admin/features/pages/cubit/store_pages_cubit.dart';
import 'package:yas_martix/admin/features/pages/presentation/screens/store_page_editor_screen.dart';
import 'package:yas_martix/admin/features/pages/presentation/screens/store_pages_screen.dart';
import 'package:yas_martix/admin/features/settings/cubit/settings_cubit.dart';
import 'package:yas_martix/core/data/models/store_page.dart';
import 'package:yas_martix/admin/features/settings/presentation/settings_screen.dart';
import 'package:yas_martix/admin/features/products/cubit/products_cubit.dart';
import 'package:yas_martix/admin/features/products/presentation/screens/product_form_screen.dart';
import 'package:yas_martix/admin/features/products/presentation/screens/products_screen.dart';
import 'package:yas_martix/admin/features/shared/section_in_progress_screen.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/theme/app_theme.dart';
import 'package:yas_martix/admin/features/media/cubit/media_cubit.dart';
import 'package:yas_martix/admin/features/media/presentation/screens/media_screen.dart';

/// The Yas-Martix admin panel (Flutter web).
class AdminApp extends StatelessWidget {
  final AdminDependencies dependencies;
  final ThemeMode themeMode;

  const AdminApp({
    super.key,
    required this.dependencies,
    this.themeMode = ThemeMode.light,
  });

  @override
  Widget build(BuildContext context) {
    final deps = dependencies;
    // Every image field in the panel can pick from the Media library.
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MediaCubit(repository: deps.mediaRepository),
        ),
        // The text pages (read when Store Pages first opens).
        BlocProvider(
          create: (_) =>
              StorePagesCubit(repository: deps.storePagesRepository)..load(),
          lazy: true,
        ),
        // The store's name and logo, shown in the sidebar (one read).
        BlocProvider(
          create: (_) => SettingsCubit(
            repository: deps.settingsRepository,
            mediaRepository: deps.mediaRepository,
          )..load(),
        ),
      ],
      child: BlocProvider(
        create: (_) => AdminAuthCubit(
          authRepository: deps.authRepository,
          userRepository: deps.userRepository,
          adminRepository: deps.adminRepository,
          localStorage: deps.localStorage,
        )..restoreSession(),
        child: BlocBuilder<AdminAuthCubit, AdminAuthState>(
          // Rebuild only when access changes, so the right pages open:
          // the login screen or the panel.
          buildWhen: (previous, current) =>
              previous.isAdmin != current.isAdmin ||
              (previous.status == AdminAuthStatus.checking) !=
                  (current.status == AdminAuthStatus.checking),
          builder: (context, auth) {
            if (auth.status == AdminAuthStatus.checking) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: YAppTheme.lightTheme,
                home: const Scaffold(body: AdminLoader()),
              );
            }
            return MaterialApp(
              key: ValueKey(auth.isAdmin),
              title: "Yas-Martix Admin",
              debugShowCheckedModeBanner: false,
              themeMode: themeMode,
              theme: _brand(YAppTheme.lightTheme),
              darkTheme: _brand(YAppTheme.darkTheme),
              initialRoute: auth.isAdmin
                  ? AdminRoutes.dashboard
                  : AdminRoutes.login,
              onGenerateRoute: (settings) =>
                  _route(settings, isAdmin: auth.isAdmin, deps: deps),
            );
          },
        ),
      ),
    );
  }

  /// The shared theme leaves Flutter's default purple on radios, segmented
  /// buttons and filled icon buttons; the panel uses the brand blue.
  static ThemeData _brand(ThemeData theme) => theme.copyWith(
    colorScheme: theme.colorScheme.copyWith(
      primary: YAppColors.primary,
      onPrimary: Colors.white,
      secondaryContainer: YAppColors.primary.withValues(alpha: 0.16),
      onSecondaryContainer: theme.brightness == Brightness.dark
          ? Colors.white
          : YAppColors.primary,
    ),
  );

  /// The route guard (the course's middleware, video 60): without admin
  /// access every path shows the login page; with it, /login and unknown
  /// paths go to the dashboard.
  static Route<Object?> _route(
    RouteSettings settings, {
    required bool isAdmin,
    required AdminDependencies deps,
  }) {
    final requested = settings.name ?? AdminRoutes.dashboard;
    final args = settings.arguments;

    // Each form page: its list, and whether the arguments it got are
    // enough. A form opened from a typed or refreshed address has no data
    // to work with, so it goes to its list instead.
    final forms = <String, (String list, bool ok)>{
      AdminRoutes.createCategory: (
        AdminRoutes.categories,
        args is CategoryFormArgs,
      ),
      AdminRoutes.editCategory: (
        AdminRoutes.categories,
        args is CategoryFormArgs && args.item != null,
      ),
      AdminRoutes.createBrand: (AdminRoutes.brands, args is BrandFormArgs),
      AdminRoutes.editBrand: (
        AdminRoutes.brands,
        args is BrandFormArgs && args.item != null,
      ),
      AdminRoutes.createProduct: (
        AdminRoutes.products,
        args is ProductFormArgs,
      ),
      AdminRoutes.editProduct: (
        AdminRoutes.products,
        args is ProductFormArgs && args.item != null,
      ),
      AdminRoutes.orderDetails: (AdminRoutes.orders, args is OrderDetailsArgs),
      AdminRoutes.createBanner: (AdminRoutes.banners, args is BannerFormArgs),
      AdminRoutes.createCoupon: (AdminRoutes.coupons, args is CouponFormArgs),
      AdminRoutes.editCoupon: (
        AdminRoutes.coupons,
        args is CouponFormArgs && args.item != null,
      ),
      AdminRoutes.editBanner: (
        AdminRoutes.banners,
        args is BannerFormArgs && args.item != null,
      ),
      AdminRoutes.customerDetails: (
        AdminRoutes.customers,
        args is CustomerDetailsArgs,
      ),
      AdminRoutes.editPage: (
        AdminRoutes.pages,
        args is String && StorePage.ids.contains(args),
      ),
    };
    final known = {
      for (final item in [...AdminMenu.main, ...AdminMenu.other]) item.route,
      ...forms.keys,
    };
    var name = !isAdmin
        ? AdminRoutes.login
        : known.contains(requested)
        ? requested
        : AdminRoutes.dashboard;
    final form = forms[name];
    if (form != null && !form.$2) name = form.$1;

    final Widget page = switch (name) {
      AdminRoutes.login => const AdminLoginScreen(),
      AdminRoutes.dashboard => BlocProvider(
        create: (_) => DashboardCubit(
          adminRepository: deps.adminRepository,
          sampleCatalog: deps.sampleCatalog,
        )..load(),
        child: const DashboardScreen(),
      ),
      AdminRoutes.categories => BlocProvider(
        create: (_) => CategoriesCubit(
          repository: deps.categoryRepository,
          adminRepository: deps.adminRepository,
        )..load(),
        child: const CategoriesScreen(),
      ),
      AdminRoutes.createCategory || AdminRoutes.editCategory => BlocProvider(
        create: (_) {
          final form = args as CategoryFormArgs;
          return CategoryFormCubit(
            repository: deps.categoryRepository,
            existing: form.existing,
            original: form.item,
          );
        },
        child: const CategoryFormScreen(),
      ),
      AdminRoutes.brands => BlocProvider(
        create: (_) => BrandsCubit(
          repository: deps.brandRepository,
          categoryRepository: deps.categoryRepository,
          adminRepository: deps.adminRepository,
        )..load(),
        child: const BrandsScreen(),
      ),
      AdminRoutes.createBrand || AdminRoutes.editBrand => BlocProvider(
        create: (_) {
          final form = args as BrandFormArgs;
          return BrandFormCubit(
            repository: deps.brandRepository,
            existing: form.existing,
            categories: form.categories,
            original: form.item,
          );
        },
        child: const BrandFormScreen(),
      ),
      AdminRoutes.products => BlocProvider(
        create: (_) => ProductsCubit(
          repository: deps.productRepository,
          brandRepository: deps.brandRepository,
          categoryRepository: deps.categoryRepository,
        )..load(),
        child: const ProductsScreen(),
      ),
      AdminRoutes.createProduct || AdminRoutes.editProduct => BlocProvider(
        create: (_) {
          final form = args as ProductFormArgs;
          return ProductFormCubit(
            repository: deps.productRepository,
            brands: form.brands,
            categories: form.categories,
            original: form.item,
          );
        },
        child: const ProductFormScreen(),
      ),
      AdminRoutes.orders => BlocProvider(
        create: (_) => OrdersCubit(
          adminRepository: deps.adminRepository,
          productRepository: deps.productRepository,
          couponRepository: deps.couponRepository,
          settingsRepository: deps.settingsRepository,
        )..load(),
        child: const OrdersScreen(),
      ),
      AdminRoutes.orderDetails => BlocProvider(
        create: (_) {
          final details = args as OrderDetailsArgs;
          return OrderDetailsCubit(
            adminRepository: deps.adminRepository,
            order: details.order,
            customer: details.customer,
            products: details.products,
            coupons: details.coupons,
            settings: details.settings,
          );
        },
        child: const OrderDetailsScreen(),
      ),
      AdminRoutes.customers => BlocProvider(
        create: (_) =>
            CustomersCubit(adminRepository: deps.adminRepository)..load(),
        child: const CustomersScreen(),
      ),
      AdminRoutes.customerDetails => BlocProvider(
        create: (_) {
          final details = args as CustomerDetailsArgs;
          return CustomerDetailsCubit(
            addressRepository: deps.addressRepository,
            productRepository: deps.productRepository,
            couponRepository: deps.couponRepository,
            settingsRepository: deps.settingsRepository,
            customer: details.customer,
            orders: details.orders,
          )..load();
        },
        child: const CustomerDetailsScreen(),
      ),
      AdminRoutes.banners => BlocProvider(
        create: (_) => BannersCubit(
          repository: deps.bannerRepository,
          brandRepository: deps.brandRepository,
          categoryRepository: deps.categoryRepository,
        )..load(),
        child: const BannersScreen(),
      ),
      AdminRoutes.createBanner || AdminRoutes.editBanner => BlocProvider(
        create: (_) {
          final form = args as BannerFormArgs;
          return BannerFormCubit(
            repository: deps.bannerRepository,
            targets: form.targets,
            original: form.item,
          );
        },
        child: const BannerFormScreen(),
      ),
      AdminRoutes.coupons => BlocProvider(
        create: (_) => CouponsCubit(
          repository: deps.couponRepository,
          adminRepository: deps.adminRepository,
        )..load(),
        child: const CouponsScreen(),
      ),
      AdminRoutes.createCoupon || AdminRoutes.editCoupon => BlocProvider(
        create: (_) {
          final form = args as CouponFormArgs;
          return CouponFormCubit(
            repository: deps.couponRepository,
            existing: form.existing,
            original: form.item,
          );
        },
        child: const CouponFormScreen(),
      ),
      AdminRoutes.media => const MediaScreen(),
      AdminRoutes.settings => const SettingsScreen(),
      AdminRoutes.pages => const StorePagesScreen(),
      AdminRoutes.editPage => StorePageEditorScreen(pageId: args as String),
      AdminRoutes.profile => Builder(
        builder: (context) {
          final admin = context.read<AdminAuthCubit>().state.admin;
          if (admin == null) return const SectionInProgressScreen(route: "");
          return BlocProvider(
            create: (_) => ProfileCubit(
              user: admin,
              userRepository: deps.userRepository,
              authRepository: deps.authRepository,
              mediaRepository: deps.mediaRepository,
            ),
            child: const ProfileScreen(),
          );
        },
      ),
      _ => SectionInProgressScreen(route: name),
    };

    return PageRouteBuilder<Object?>(
      settings: RouteSettings(name: name, arguments: settings.arguments),
      pageBuilder: (_, _, _) => page,
      transitionDuration: Duration.zero,
    );
  }
}
