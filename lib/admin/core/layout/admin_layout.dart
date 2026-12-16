import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/widgets/admin_colors.dart';
import 'package:yas_martix/admin/core/layout/admin_breakpoints.dart';
import 'package:yas_martix/admin/core/layout/admin_header.dart';
import 'package:yas_martix/admin/core/layout/admin_sidebar.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// One responsive layout for every admin page (course video 62):
/// fixed sidebar on desktop, a drawer on tablet and mobile.
/// Each page passes only its route and content.
class AdminLayout extends StatelessWidget {
  final String route;
  final Widget child;

  /// Shown under the title; the dashboard has none.
  final bool showBreadcrumbs;

  /// A sub-page's own title (e.g. "Create Category"); the menu page's
  /// name when null. With a title, the menu page becomes a breadcrumb.
  final String? title;

  /// Buttons at the right of the title (e.g. "Upload Images").
  final List<Widget> actions;

  /// A bar kept at the bottom of the page (e.g. Discard / Save).
  final Widget? bottomBar;

  const AdminLayout({
    super.key,
    required this.route,
    required this.child,
    this.showBreadcrumbs = true,
    this.title,
    this.actions = const [],
    this.bottomBar,
  });

  @override
  Widget build(BuildContext context) {
    final desktop = AdminBreakpoints.isDesktop(context);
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
                if (showBreadcrumbs) _Breadcrumbs(route: route, title: title),
                // Full width, so the actions sit at the right edge.
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: YSizes.spaceBtwItems,
                    runSpacing: YSizes.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // A sub-page has a back arrow, as in the course.
                          if (title != null) ...[
                            IconButton(
                              tooltip: "Back",
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(Iconsax.arrow_left),
                            ),
                            const SizedBox(width: YSizes.xs),
                          ],
                          Flexible(
                            child: Text(
                              title ?? AdminMenu.labelOf(route),
                              style: Theme.of(context).textTheme.headlineSmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (actions.isNotEmpty)
                        Row(mainAxisSize: MainAxisSize.min, children: actions),
                    ],
                  ),
                ),
                const SizedBox(height: YSizes.spaceBtwSections),
                child,
              ],
            ),
          ),
        ),
        if (bottomBar != null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: AdminColors.card(context),
              border: Border(
                top: BorderSide(
                  color:
                      AdminColors.cardBorder(context) ??
                      Theme.of(context).dividerColor,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AdminBreakpoints.isMobile(context)
                    ? YSizes.md
                    : YSizes.lg,
                vertical: YSizes.md,
              ),
              child: SizedBox(width: double.infinity, child: bottomBar),
            ),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: AdminColors.page(context),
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

/// "Dashboard / Products" or "Dashboard / Categories / Create Category"
/// (course video 77); every part but the last is a link.
class _Breadcrumbs extends StatelessWidget {
  final String route;
  final String? title;

  const _Breadcrumbs({required this.route, this.title});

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
          if (title != null) ...[
            InkWell(
              onTap: () => Navigator.of(context).maybePop(),
              child: Text(AdminMenu.labelOf(route), style: style),
            ),
            Text("  /  ", style: style),
          ],
          Flexible(
            child: Text(
              title ?? AdminMenu.labelOf(route),
              style: style,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
