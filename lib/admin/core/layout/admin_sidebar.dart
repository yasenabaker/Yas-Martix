import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/features/auth/cubit/admin_auth_cubit.dart';
import 'package:yas_martix/admin/features/settings/cubit/settings_cubit.dart';
import 'package:yas_martix/core/helpers/app_image.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// The menu (course video 64): MENU and OTHER sections; the open page is
/// a filled blue pill.
class AdminSidebar extends StatelessWidget {
  final String currentRoute;

  const AdminSidebar({super.key, required this.currentRoute});

  static const double width = 260;

  void _open(BuildContext context, String route) {
    Scaffold.maybeOf(context)?.closeDrawer();
    if (route == currentRoute) return;
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: dark ? YAppColors.black : YAppColors.white,
        border: Border(
          right: BorderSide(
            color: dark ? YAppColors.darkerGrey : YAppColors.grey,
          ),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: YSizes.md),
          children: [
            const SizedBox(height: YSizes.lg),
            // The uploaded logo and store name (Settings), else the
            // bundled Yas-Martix logo.
            BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, state) {
                final s = state.settings;
                if (s.logo.isEmpty) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Image.asset(
                      dark
                          ? YImageStrings.darkAppLogo
                          : YImageStrings.lightAppLogo,
                      height: 52,
                      semanticLabel: s.storeName,
                    ),
                  );
                }
                return Row(
                  children: [
                    Image(
                      image: AppImage.provider(s.logo),
                      height: 48,
                      width: 48,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: YSizes.sm),
                    Expanded(
                      child: Text(
                        s.storeName,
                        style: Theme.of(context).textTheme.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: YSizes.spaceBtwSections),
            const _SectionLabel("MENU"),
            for (final item in AdminMenu.main)
              _MenuTile(
                item: item,
                selected: item.route == currentRoute,
                onTap: () => _open(context, item.route),
              ),
            const SizedBox(height: YSizes.spaceBtwItems),
            const _SectionLabel("OTHER"),
            for (final item in AdminMenu.other)
              _MenuTile(
                item: item,
                selected: item.route == currentRoute,
                onTap: () => _open(context, item.route),
              ),
            _MenuTile(
              item: const AdminMenuItem("", "Logout", Iconsax.logout),
              selected: false,
              onTap: () => context.read<AdminAuthCubit>().logout(),
            ),
            const SizedBox(height: YSizes.lg),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: YSizes.sm, bottom: YSizes.sm),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelMedium!.copyWith(letterSpacing: 1.2),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final AdminMenuItem item;
  final bool selected;
  final VoidCallback onTap;

  const _MenuTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? YAppColors.white : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: YSizes.xs),
      child: Material(
        color: selected ? YAppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: YSizes.md,
              vertical: YSizes.sm + 4,
            ),
            child: Row(
              children: [
                Icon(item.icon, size: YSizes.iconsMd - 2, color: color),
                const SizedBox(width: YSizes.md),
                Expanded(
                  child: Text(
                    item.label,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium!.copyWith(color: color),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
