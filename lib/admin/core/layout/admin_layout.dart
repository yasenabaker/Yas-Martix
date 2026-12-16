import 'package:flutter/material.dart';
import 'package:yas_martix/admin/core/layout/admin_breakpoints.dart';
import 'package:yas_martix/admin/core/layout/admin_header.dart';
import 'package:yas_martix/admin/core/layout/admin_sidebar.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// One responsive layout for every admin page (course video 62):
/// fixed sidebar on desktop, a drawer on tablet and mobile.
/// Each page passes only its route and content.
class AdminLayout extends StatelessWidget {
  final String route;
  final Widget child;

  /// Shown under the title; the dashboard has none.
  final bool showBreadcrumbs;

  const AdminLayout({
    super.key,
    required this.route,
    required this.child,
    this.showBreadcrumbs = true,
  });

  @override
  Widget build(BuildContext context) {
    final desktop = AdminBreakpoints.isDesktop(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final page = Column(
      children: [
        const AdminHeader(),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(
              AdminBreakpoints.isMobile(context) ? YSizes.md : YSizes.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showBreadcrumbs) _Breadcrumbs(route: route),
                Text(
                  AdminMenu.labelOf(route),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: YSizes.spaceBtwSections),
                child,
              ],
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: dark ? YAppColors.dark : YAppColors.light,
      drawer: desktop ? null : Drawer(child: AdminSidebar(currentRoute: route)),
      body: desktop
          ? Row(
              children: [
                AdminSidebar(currentRoute: route),
                Expanded(child: page),
              ],
            )
          : page,
    );
  }
}

/// "Dashboard / Products" (course video 77); the first part is a link.
class _Breadcrumbs extends StatelessWidget {
  final String route;

  const _Breadcrumbs({required this.route});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    return Padding(
      padding: const EdgeInsets.only(bottom: YSizes.sm),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(
              context,
            ).pushReplacementNamed(AdminRoutes.dashboard),
            child: Text("Dashboard", style: style),
          ),
          Text("  /  ", style: style),
          Flexible(
            child: Text(
              AdminMenu.labelOf(route),
              style: style,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
