import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';

class AddNewAddress extends StatefulWidget {
  const AddNewAddress({super.key});

  @override
  State<AddNewAddress> createState() => _AddNewAddressState();
}

class _AddNewAddressState extends State<AddNewAddress> {
  final _formKey = GlobalKey<FormState>();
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

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AddressCubit>().addAddress(
      name: _name.text,
      phoneNumber: _phone.text,
      street: _street.text,
      postalCode: _postalCode.text,
      city: _city.text,
      state: _state.text,
      country: _country.text,
    );
    YHelperFunctions.showSnackBar(context, "Address saved");
    Navigator.of(context).pop();
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator:
          validator ?? (value) => YValidator.validateEmptyText(label, value),
      decoration: InputDecoration(prefixIcon: Icon(icon), labelText: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Appbar
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(
          "Add New Address",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),

      /// Body
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _field(_name, "Name", Iconsax.user),
                const SizedBox(height: YSizes.spaceBtwInputFields),
                _field(
                  _phone,
                  "Phone Number",
                  Iconsax.mobile,
                  validator: YValidator.validatePhoneNumber,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: YSizes.spaceBtwInputFields),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _field(_street, "Street", Iconsax.building_31),
                    ),
                    const SizedBox(width: YSizes.spaceBtwInputFields),
                    Expanded(
                      child: _field(
                        _postalCode,
                        "Postal Code",
                        Iconsax.code,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: YSizes.spaceBtwInputFields),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _field(_city, "City", Iconsax.building)),
                    const SizedBox(width: YSizes.spaceBtwInputFields),
                    Expanded(child: _field(_state, "State", Iconsax.activity)),
                  ],
                ),
                const SizedBox(height: YSizes.spaceBtwInputFields),
                _field(_country, "Country", Iconsax.global),

                const SizedBox(height: YSizes.spaceBtwSections),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _save,
                    child: const Text("Save"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
