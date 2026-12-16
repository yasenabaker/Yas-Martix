import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/images/app_picture.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/list/admin_list_table.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_colors.dart';
import 'package:yas_martix/admin/features/products/cubit/products_cubit.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';

/// Products table (course videos 100, 104): product, stock, sold, brand,
/// price, date. Hidden products are marked so they are not mistaken for
/// live ones.
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  static final _date = DateFormat("dd/MM/yyyy 'at' HH:mm");

  static String _money(double value) =>
      "\$${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2)}";

  static String price(ProductModel item) {
    final (low, high) = ProductsCubit.priceRange(item);
    return low == high ? _money(low) : "${_money(low)} - ${_money(high)}";
  }

  Future<void> _openForm(BuildContext context, [ProductModel? item]) async {
    final cubit = context.read<ProductsCubit>();
    final saved = await Navigator.of(context).pushNamed(
      item == null ? AdminRoutes.createProduct : AdminRoutes.editProduct,
      arguments: (
        item: item,
        brands: cubit.brands,
        categories: cubit.categories,
      ),
    );
    if (saved is ProductModel) cubit.upsert(saved);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();
    final textTheme = Theme.of(context).textTheme;
    return AdminLayout(
      route: AdminRoutes.products,
      child: AdminListTable<ProductModel, ProductsCubit>(
        imagesOf: (p) => p.images.take(1),
        createLabel: "Add Product",
        onCreate: () => _openForm(context),
        onEdit: (item) => _openForm(context, item),
        searchHint: "Search products or brands",
        pluralName: "products",
        describe: (item) => 'The product "${item.title}"',
        minWidth: 980,
        columns: const [
          AdminColumn("Product", sortable: true, size: ColumnSize.L),
          AdminColumn("Stock", sortable: true, size: ColumnSize.S),
          AdminColumn("Sold", sortable: true, size: ColumnSize.S),
          AdminColumn("Brand"),
          AdminColumn("Price", sortable: true),
          AdminColumn("Date", sortable: true),
        ],
        cells: (context, item) {
          final brand = cubit.brandOf(item);
          return [
            DataCell(
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    padding: const EdgeInsets.all(YSizes.xs),
                    decoration: BoxDecoration(
                      color: YAppColors.light,
                      borderRadius: BorderRadius.circular(
                        YSizes.borderRadiusMd,
                      ),
                    ),
                    child: item.images.isEmpty
                        ? null
                        : AppPicture(item.thumbnail),
                  ),
                  const SizedBox(width: YSizes.spaceBtwItems / 2),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyLarge!.copyWith(
                            color: AdminColors.link(context),
                          ),
                        ),
                        if (!item.isPublished || item.isVariable)
                          Text(
                            [
                              if (!item.isPublished) "Hidden",
                              if (item.isVariable)
                                "${item.variations.length} variations",
                            ].join(" · "),
                            style: textTheme.labelMedium,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            DataCell(
              Text(
                "${item.stock}",
                style: item.stock == 0
                    ? textTheme.bodyMedium!.copyWith(color: YAppColors.error)
                    : null,
              ),
            ),
            DataCell(Text("${item.soldQuantity}")),
            DataCell(
              Row(
                children: [
                  if (brand != null && brand.image.isNotEmpty) ...[
                    // Light tile: black logos stay visible in dark mode.
                    Container(
                      width: 32,
                      height: 32,
                      padding: const EdgeInsets.all(YSizes.xs),
                      decoration: BoxDecoration(
                        color: YAppColors.light,
                        borderRadius: BorderRadius.circular(
                          YSizes.borderRadiusSm,
                        ),
                      ),
                      child: AppPicture(brand.image),
                    ),
                    const SizedBox(width: YSizes.sm),
                  ],
                  Flexible(
                    child: Text(
                      brand?.name ?? "",
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            DataCell(Text(price(item))),
            DataCell(
              Text(item.createdAt == null ? "" : _date.format(item.createdAt!)),
            ),
          ];
        },
      ),
    );
  }
}
