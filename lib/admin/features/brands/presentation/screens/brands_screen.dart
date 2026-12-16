import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/list/admin_list_table.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_colors.dart';
import 'package:yas_martix/admin/features/brands/cubit/brands_cubit.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// Brands table (course videos 87, 98-99): brand, its categories as
/// chips, featured, date.
class BrandsScreen extends StatelessWidget {
  const BrandsScreen({super.key});

  static final _date = DateFormat("dd/MM/yyyy 'at' HH:mm");

  Future<void> _openForm(BuildContext context, [BrandModel? item]) async {
    final cubit = context.read<BrandsCubit>();
    final saved = await Navigator.of(context).pushNamed(
      item == null ? AdminRoutes.createBrand : AdminRoutes.editBrand,
      arguments: (
        item: item,
        existing: cubit.state.all,
        categories: cubit.categories,
      ),
    );
    if (saved is BrandModel) cubit.upsert(saved);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BrandsCubit>();
    return AdminLayout(
      route: AdminRoutes.brands,
      child: AdminListTable<BrandModel, BrandsCubit>(
        createLabel: "Create New Brand",
        onCreate: () => _openForm(context),
        onEdit: (item) => _openForm(context, item),
        searchHint: "Search brands or categories",
        pluralName: "brands",
        describe: (item) => 'The brand "${item.name}"',
        columns: const [
          AdminColumn("Brand", sortable: true),
          AdminColumn("Categories", size: ColumnSize.L),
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
          DataCell(
            // Chips scroll sideways instead of growing the row.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final name in cubit.categoryNames(item))
                    Padding(
                      padding: const EdgeInsets.only(right: YSizes.xs),
                      child: Chip(
                        label: Text(name),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                ],
              ),
            ),
          ),
          DataCell(
            Icon(
              item.isFeatured ? Iconsax.heart5 : Iconsax.heart,
              color: AdminColors.link(context),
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
