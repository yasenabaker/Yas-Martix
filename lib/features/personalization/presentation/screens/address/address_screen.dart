import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/common/widgets/layouts/page_body.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/empty_state/empty_state.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/address_card.dart';

class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddressCubit>();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            YHelperFunctions.navigateToScreen(context, AppRoutes.addNewAddress),
        backgroundColor: YAppColors.primary,
        child: const Icon(Iconsax.add, color: YAppColors.white),
      ),

      /// Appbar
      appBar: CustomAppBar(
        title: Text(
          "Addresses",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        showBackArrow: true,
      ),

      /// Body
      body: BlocConsumer<AddressCubit, AddressState>(
        listenWhen: (previous, current) =>
            current.errorMessage.isNotEmpty &&
            previous.errorMessage != current.errorMessage,
        listener: (context, state) =>
            YLoaders.error(context, "Oh snap!", message: state.errorMessage),
        builder: (context, state) {
          if (state.isLoading && state.addresses.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.addresses.isEmpty) {
            return const EmptyState(
              icon: Iconsax.location,
              title: "No addresses yet",
              subTitle: "Tap + to add your first delivery address.",
            );
          }
          return PageBody(
            child: Column(
              children: [
                Text(
                  "Tap an address to deliver your orders there.",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: YSizes.spaceBtwItems),
                for (final address in state.addresses)
                  AddressCard(
                    address: address,
                    isSelected: address.id == state.selectedId,
                    onTap: () => cubit.selectAddress(address.id),
                    // Asks first: a deleted address can't be brought back.
                    onDelete: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (dialog) => AlertDialog(
                          title: const Text("Delete address?"),
                          content: Text(
                            "${address.name}, ${address.city} will be "
                            "removed from your addresses.",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(dialog).pop(false),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(dialog).pop(true),
                              child: const Text("Delete"),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) cubit.deleteAddress(address.id);
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
