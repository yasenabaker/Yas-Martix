import 'package:flutter/material.dart';
import 'package:yas_martix/core/helpers/masking.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_breakpoints.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/features/auth/cubit/admin_auth_cubit.dart';
import 'package:yas_martix/core/common/widgets/images/circular_image.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Top bar (course video 63): menu button below desktop, page search,
/// and the signed-in admin's name and email.
class AdminHeader extends StatelessWidget implements PreferredSizeWidget {
  const AdminHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(72);

  /// The course's "Search anything..." box does nothing. Here it opens the
  /// page whose name matches what was typed.
  static void _search(BuildContext context, String query) {
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return;
    for (final item in [...AdminMenu.main, ...AdminMenu.other]) {
      if (item.label.toLowerCase().contains(text)) {
        Navigator.of(context).pushReplacementNamed(item.route);
        return;
      }
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('No page matches "$query"')));
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.select((AdminAuthCubit c) => c.state.admin);
    final desktop = AdminBreakpoints.isDesktop(context);
    final mobile = AdminBreakpoints.isMobile(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: preferredSize.height,
      padding: const EdgeInsets.symmetric(horizontal: YSizes.md),
      decoration: BoxDecoration(
        color: dark ? YAppColors.black : YAppColors.white,
        border: Border(
          bottom: BorderSide(
            color: dark ? YAppColors.darkerGrey : YAppColors.grey,
          ),
        ),
      ),
      child: Row(
        children: [
          if (!desktop)
            IconButton(
              tooltip: "Menu",
              icon: const Icon(Iconsax.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          if (!mobile)
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: TextField(
                  onSubmitted: (value) => _search(context, value),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Iconsax.search_normal),
                    hintText: "Search anything...",
                    isDense: true,
                  ),
                ),
              ),
            ),
          const Spacer(),
          // As in the course: bell, then the admin at the far right.
          IconButton(
            tooltip: "Notifications",
            onPressed: () {},
            icon: const Icon(Iconsax.notification),
          ),
          const SizedBox(width: YSizes.sm),
          CircularImage(
            imageURL: (admin?.image.isNotEmpty ?? false)
                ? admin!.image
                : YImageStrings.user,
            width: 40,
            height: 40,
            padding: 2,
          ),
          if (!mobile && admin != null) ...[
            const SizedBox(width: YSizes.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    admin.fullName.isEmpty ? admin.userName : admin.fullName,
                    style: Theme.of(context).textTheme.titleSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    Masking.email(admin.email),
                    style: Theme.of(context).textTheme.labelMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
