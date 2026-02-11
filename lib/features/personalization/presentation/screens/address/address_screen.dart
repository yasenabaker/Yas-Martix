import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/address_card.dart';

class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            YHelperFunctions.navigateToScreen(context, AppRoutes.addNewAddress),
        backgroundColor: YAppColors.primary,
        child: Icon(Iconsax.add, color: YAppColors.white),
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: Column(
            children: [
              /// Address Card
              const AddressCard(isSelected: true),
              const AddressCard(isSelected: false),
              const AddressCard(isSelected: false),
            ],
          ),
        ),
      ),
    );
  }
}
