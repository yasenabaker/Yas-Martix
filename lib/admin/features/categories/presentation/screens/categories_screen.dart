import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/widgets/admin_colors.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/list/admin_list_table.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/features/categories/cubit/categories_cubit.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// Categories table (course videos 86, 92-96).
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static final _date = DateFormat("dd/MM/yyyy 'at' HH:mm");

  Future<void> _openForm(BuildContext context, [CategoryModel? item]) async {
    final cubit = context.read<CategoriesCubit>();
    final saved = await Navigator.of(context).pushNamed(
      item == null ? AdminRoutes.createCategory : AdminRoutes.editCategory,
      arguments: (item: item, existing: cubit.state.all),
    );
    if (saved is CategoryModel) cubit.upsert(saved);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CategoriesCubit>();
    return AdminLayout(
      route: AdminRoutes.categories,
      child: AdminListTable<CategoryModel, CategoriesCubit>(
        createLabel: "Create New Category",
        onCreate: () => _openForm(context),
        onEdit: (item) => _openForm(context, item),
        searchHint: "Search categories",
        pluralName: "categories",
        describe: (item) => 'The category "${item.name}"',
        columns: const [
          AdminColumn("Category", sortable: true, size: ColumnSize.L),
          AdminColumn("Parent Category"),
          AdminColumn("Featured", size: ColumnSize.S),
          AdminColumn("Date", sortable: true),
        ],
        cells: (context, item) => [
          DataCell(
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(YSizes.xs + 2),
                  decoration: BoxDecoration(
                    color: YAppColors.light,
                    borderRadius: BorderRadius.circular(YSizes.borderRadiusMd),
                  ),
                  child: item.image.isEmpty
                      ? null
                      : Image(image: AppImage.provider(item.image)),
                ),
                const SizedBox(width: YSizes.spaceBtwItems / 2),
                Expanded(
                  child: Text(
                    item.name,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: AdminColors.link(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          DataCell(Text(cubit.parentName(item))),
          DataCell(
            Icon(
              item.isFeatured ? Iconsax.heart5 : Iconsax.heart,
              color: YAppColors.primary,
              semanticLabel: item.isFeatured ? "Featured" : "Not featured",
            ),
          ),
          DataCell(
            Text(item.createdAt == null ? "" : _date.format(item.createdAt!)),
          ),
        ],
      ),
    );
  }
}
