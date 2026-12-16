import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/list/admin_list_table.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_colors.dart';
import 'package:yas_martix/admin/features/coupons/cubit/coupons_cubit.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';

/// Coupons table.
class CouponsScreen extends StatelessWidget {
  const CouponsScreen({super.key});

  static final _date = DateFormat("dd MMM yyyy");

  Future<void> _openForm(BuildContext context, [CouponModel? item]) async {
    final cubit = context.read<CouponsCubit>();
    final saved = await Navigator.of(context).pushNamed(
      item == null ? AdminRoutes.createCoupon : AdminRoutes.editCoupon,
      arguments: (item: item, existing: cubit.state.all),
    );
    if (saved is CouponModel) cubit.upsert(saved);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CouponsCubit>();
    final now = DateTime.now();
    return AdminLayout(
      route: AdminRoutes.coupons,
      child: AdminListTable<CouponModel, CouponsCubit>(
        createLabel: "Create New Coupon",
        onCreate: () => _openForm(context),
        onEdit: (item) => _openForm(context, item),
        searchHint: "Search codes",
        pluralName: "coupons",
        describe: (item) => 'The code "${item.code}"',
        columns: const [
          AdminColumn("Code", sortable: true),
          AdminColumn("Discount"),
          AdminColumn("Minimum order"),
          AdminColumn("Expires", sortable: true),
          AdminColumn("Used", sortable: true, size: ColumnSize.S),
          AdminColumn("Status", size: ColumnSize.S),
        ],
        cells: (context, item) {
          final (label, color) = !item.active
              ? ("Off", YAppColors.darkGrey)
              : item.isExpired(now)
              ? ("Expired", YAppColors.error)
              : ("Active", YAppColors.success);
          return [
            DataCell(
              Text(
                item.code,
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                  color: AdminColors.link(context),
                  letterSpacing: 1,
                ),
              ),
            ),
            DataCell(Text(item.label)),
            DataCell(
              Text(item.minimumOrder == 0 ? "Any" : item.minimumOrder.asPrice),
            ),
            DataCell(
              Text(
                item.expiresAt == null
                    ? "Never"
                    : _date.format(item.expiresAt!),
              ),
            ),
            DataCell(Text("${cubit.uses[item.code] ?? 0}")),
            DataCell(
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: YSizes.sm + 4,
                  vertical: YSizes.xs,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(YSizes.cardRadiusSm),
                ),
                child: Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium!.copyWith(color: color),
                ),
              ),
            ),
          ];
        },
      ),
    );
  }
}
