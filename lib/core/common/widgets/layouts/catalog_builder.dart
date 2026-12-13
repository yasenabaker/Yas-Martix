import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';

/// Shows a loader or an error until the catalogue is ready,
/// then builds the child with the loaded catalogue.
class CatalogBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, CatalogLoaded catalog) builder;

  const CatalogBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, state) {
        return switch (state) {
          CatalogLoaded() => builder(context, state),
          CatalogError(:final message) => Padding(
            padding: const EdgeInsets.all(YSizes.defaultSpace),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: YSizes.spaceBtwItems),
                AppButton.outlined(
                  text: "Try again",
                  fullWidth: false,
                  onPressed: () => context.read<CatalogCubit>().loadCatalog(),
                ),
              ],
            ),
          ),
          _ => const Padding(
            padding: EdgeInsets.all(YSizes.defaultSpace),
            child: Center(child: CircularProgressIndicator()),
          ),
        };
      },
    );
  }
}
