import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';

class BillingAddressSection extends StatelessWidget {
  const BillingAddressSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddressCubit, AddressState>(
      builder: (context, state) {
        final address = state.selectedAddress;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Address
            SectionHeading(
              title: "Shipping Address",
              buttonTitle: address == null ? "Add" : "Change",
              onPressed: () =>
                  YHelperFunctions.navigateToScreen(context, AppRoutes.address),
            ),
            if (address == null)
              Text(
                "Please add a shipping address",
                style: Theme.of(context).textTheme.bodyMedium,
              )
            else ...[
              Text(address.name, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: YSizes.spaceBtwItems / 2),
              Row(
                children: [
                  const Icon(Icons.phone, color: Colors.grey, size: 16),
                  const SizedBox(width: YSizes.spaceBtwItems),
                  Text(
                    address.phoneNumber,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: YSizes.spaceBtwItems / 2),
              Row(
                children: [
                  const Icon(
                    Icons.location_history,
                    color: Colors.grey,
                    size: 16,
                  ),
                  const SizedBox(width: YSizes.spaceBtwItems),
                  Expanded(
                    child: Text(
                      address.fullAddress,
                      style: Theme.of(context).textTheme.bodyMedium,
                      softWrap: true,
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
