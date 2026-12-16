import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/pages/cubit/store_pages_cubit.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// The text pages the app shows under Help & Legal.
class StorePagesScreen extends StatelessWidget {
  const StorePagesScreen({super.key});

  static const _icons = {
    "help": Iconsax.message_question,
    "shipping": Iconsax.truck_fast,
    "privacy": Iconsax.shield_tick,
    "terms": Iconsax.document_text,
    "about": Iconsax.info_circle,
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AdminLayout(
      route: AdminRoutes.pages,
      child: BlocBuilder<StorePagesCubit, StorePagesState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return AdminCard(
            padding: const EdgeInsets.all(YSizes.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Shown in the app under Profile › Help & Legal, and linked "
                  "from the sign-up form.",
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: YSizes.spaceBtwItems),
                for (final page in state.pages)
                  Container(
                    margin: const EdgeInsets.only(top: YSizes.sm),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                      border: Border.all(
                        color: YAppColors.grey.withValues(alpha: 0.6),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: YSizes.md,
                        vertical: YSizes.xs,
                      ),
                      leading: Icon(_icons[page.id], color: YAppColors.primary),
                      title: Text(page.title, style: textTheme.titleMedium),
                      subtitle: Text(
                        // The first line of text, headings skipped.
                        page.body
                            .split("\n")
                            .map((l) => l.trim())
                            .firstWhere(
                              (l) => l.isNotEmpty && !l.startsWith("#"),
                              orElse: () => "",
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        tooltip: "Edit ${page.title}",
                        icon: const Icon(
                          Iconsax.edit,
                          color: YAppColors.primary,
                        ),
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed(AdminRoutes.editPage, arguments: page.id),
                      ),
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AdminRoutes.editPage, arguments: page.id),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
