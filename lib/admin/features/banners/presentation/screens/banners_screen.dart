import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/list/admin_list_table.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_colors.dart';
import 'package:yas_martix/admin/features/banners/cubit/banners_cubit.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// Banners table (course video 110).
class BannersScreen extends StatelessWidget {
  const BannersScreen({super.key});

  static final _date = DateFormat("dd/MM/yyyy 'at' HH:mm");

  Future<void> _openForm(BuildContext context, [BannerModel? item]) async {
    final cubit = context.read<BannersCubit>();
    final saved = await Navigator.of(context).pushNamed(
      item == null ? AdminRoutes.createBanner : AdminRoutes.editBanner,
      arguments: (item: item, targets: cubit.targets),
    );
    if (saved is BannerModel) cubit.upsert(saved);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BannersCubit>();
    return AdminLayout(
      route: AdminRoutes.banners,
      child: AdminListTable<BannerModel, BannersCubit>(
        createLabel: "Create New Banner",
        onCreate: () => _openForm(context),
        onEdit: (item) => _openForm(context, item),
        searchHint: "Search by link",
        pluralName: "banners",
        describe: (item) => "This banner",
        columns: const [
          AdminColumn("Banner", size: ColumnSize.L),
          AdminColumn("Opens"),
          AdminColumn("Active", size: ColumnSize.S),
          AdminColumn("Date", sortable: true),
        ],
        cells: (context, item) => [
          DataCell(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: YSizes.xs),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(YSizes.borderRadiusMd),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image(
                    image: AppImage.provider(item.image),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          DataCell(
            Text(
              cubit.targetLabel(item.target),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          DataCell(
            Icon(
              item.active ? Iconsax.eye : Iconsax.eye_slash,
              color: AdminColors.link(context),
              semanticLabel: item.active ? "Active" : "Hidden",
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
