import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/address_text_field.dart';

/// New address form. Saves through [AddressCubit] and closes the screen.
class AddressForm extends StatefulWidget {
  const AddressForm({super.key});

  @override
  State<AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<AddressForm> {
  final _formKey = GlobalKey<FormState>();

  /// Validate only after the first submit, then on every change,
  /// so errors disappear as soon as the user fixes them.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _street = TextEditingController();
  final _postalCode = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _country = TextEditingController();

  @override
  void dispose() {
    for (final controller in [
      _name,
      _phone,
      _street,
      _postalCode,
      _city,
      _state,
      _country,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final cubit = context.read<AddressCubit>();
    final saved = await cubit.addAddress(
      name: _name.text,
      phoneNumber: _phone.text,
      street: _street.text,
      postalCode: _postalCode.text,
      city: _city.text,
      state: _state.text,
      country: _country.text,
    );
    if (!mounted) return;
    if (!saved) {
      YLoaders.error(
        context,
        "Address not saved",
        message: cubit.state.errorMessage,
      );
      return;
    }
    YLoaders.success(context, "Address saved");
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: _autovalidateMode,
      child: Column(
        children: [
          AddressTextField(
            controller: _name,
            label: "Name",
            icon: Iconsax.user,
          ),
          const SizedBox(height: YSizes.spaceBtwInputFields),
          AddressTextField(
            controller: _phone,
            label: "Phone Number",
            icon: Iconsax.mobile,
            validator: YValidator.validatePhoneNumber,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: YSizes.spaceBtwInputFields),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AddressTextField(
                  controller: _street,
                  label: "Street",
                  icon: Iconsax.building_31,
                ),
              ),
              const SizedBox(width: YSizes.spaceBtwInputFields),
              Expanded(
                child: AddressTextField(
                  controller: _postalCode,
                  label: "Postal Code",
                  icon: Iconsax.code,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: YSizes.spaceBtwInputFields),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AddressTextField(
                  controller: _city,
                  label: "City",
                  icon: Iconsax.building,
                ),
              ),
              const SizedBox(width: YSizes.spaceBtwInputFields),
              Expanded(
                child: AddressTextField(
                  controller: _state,
                  label: "State",
                  icon: Iconsax.activity,
                ),
              ),
            ],
          ),
          const SizedBox(height: YSizes.spaceBtwInputFields),
          AddressTextField(
            controller: _country,
            label: "Country",
            icon: Iconsax.global,
          ),

          const SizedBox(height: YSizes.spaceBtwSections),
          BlocBuilder<AddressCubit, AddressState>(
            buildWhen: (previous, current) =>
                previous.isLoading != current.isLoading,
            builder: (context, state) => AppButton(
              text: "Save",
              isLoading: state.isLoading,
              onPressed: _save,
            ),
          ),
        ],
      ),
    );
  }
}
