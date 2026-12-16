import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/admin/admin_dependencies.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_loader.dart';
import 'package:yas_martix/admin/features/auth/cubit/admin_auth_cubit.dart';
import 'package:yas_martix/admin/features/auth/presentation/admin_login_screen.dart';
import 'package:yas_martix/admin/features/categories/cubit/categories_cubit.dart';
import 'package:yas_martix/admin/features/categories/cubit/category_form_cubit.dart';
import 'package:yas_martix/admin/features/categories/presentation/screens/categories_screen.dart';
import 'package:yas_martix/admin/features/categories/presentation/screens/category_form_screen.dart';
import 'package:yas_martix/admin/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:yas_martix/admin/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:yas_martix/admin/features/shared/section_in_progress_screen.dart';
import 'package:yas_martix/core/theme/app_theme.dart';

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
    return BlocProvider(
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
            theme: YAppTheme.lightTheme,
            darkTheme: YAppTheme.darkTheme,
            initialRoute: auth.isAdmin
                ? AdminRoutes.dashboard
                : AdminRoutes.login,
            onGenerateRoute: (settings) =>
                _route(settings, isAdmin: auth.isAdmin, deps: deps),
          );
        },
      ),
    );
  }

  /// The route guard (the course's middleware, video 60): without admin
  /// access every path shows the login page; with it, /login and unknown
  /// paths go to the dashboard.
  static Route<Object?> _route(
    RouteSettings settings, {
    required bool isAdmin,
    required AdminDependencies deps,
  }) {
    final requested = settings.name ?? AdminRoutes.dashboard;
    final known = [
      for (final item in [...AdminMenu.main, ...AdminMenu.other]) item.route,
      AdminRoutes.createCategory,
      AdminRoutes.editCategory,
    ];
    var name = !isAdmin
        ? AdminRoutes.login
        : known.contains(requested)
        ? requested
        : AdminRoutes.dashboard;

    // A form opened from a typed or refreshed address has no data to
    // work with: go to its list instead.
    final args = settings.arguments;
    final formArgs = args is CategoryFormArgs ? args : null;
    if ((name == AdminRoutes.createCategory && formArgs == null) ||
        (name == AdminRoutes.editCategory && formArgs?.item == null)) {
      name = AdminRoutes.categories;
    }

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
        create: (_) => CategoryFormCubit(
          repository: deps.categoryRepository,
          existing: formArgs!.existing,
          original: formArgs.item,
        ),
        child: const CategoryFormScreen(),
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
