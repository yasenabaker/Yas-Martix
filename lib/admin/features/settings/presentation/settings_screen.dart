import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/settings/cubit/settings_cubit.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';

/// Store settings (course video 113), used by the app's checkout.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      route: AdminRoutes.settings,
      child: BlocConsumer<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (state.errorMessage.isNotEmpty) {
            YLoaders.error(context, "Not saved", message: state.errorMessage);
          } else if (state.saved) {
            YLoaders.success(context, "Settings saved");
          }
        },
        buildWhen: (a, b) => a.isLoading != b.isLoading,
        builder: (context, state) => state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : _Form(settings: state.settings),
      ),
    );
  }
}

class _Form extends StatefulWidget {
  final StoreSettings settings;
  const _Form({required this.settings});

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name, _tax, _shipping, _free;

  static String _n(double v) => v.toStringAsFixed(v % 1 == 0 ? 0 : 2);

  @override
  void initState() {
    super.initState();
    final s = widget.settings;
    _name = TextEditingController(text: s.storeName);
    _tax = TextEditingController(text: _n(s.taxRate));
    _shipping = TextEditingController(text: _n(s.shippingFee));
    _free = TextEditingController(text: _n(s.freeShippingOver));
    for (final c in [_tax, _shipping, _free]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _tax, _shipping, _free]) {
      c.dispose();
    }
    super.dispose();
  }

  /// What a $100 order would pay with the values typed now.
  String get _example {
    final s = StoreSettings(
      taxRate: double.tryParse(_tax.text) ?? 0,
      shippingFee: double.tryParse(_shipping.text) ?? 0,
      freeShippingOver: double.tryParse(_free.text) ?? 0,
    );
    const subtotal = 100.0;
    final tax = s.taxFor(subtotal), ship = s.shippingFor(subtotal);
    return "A \$100 order: tax ${tax.asPrice}, shipping ${ship.asPrice}, "
        "total ${(subtotal + tax + ship).asPrice}.";
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final textTheme = Theme.of(context).textTheme;
    final numbers = [FilteringTextInputFormatter.allow(RegExp(r"[0-9.]"))];
    Widget field(
      TextEditingController c,
      String label,
      IconData icon,
      String? Function(String?) validator, {
      String? helper,
      bool number = true,
    }) => TextFormField(
      controller: c,
      validator: validator,
      inputFormatters: number ? numbers : null,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 2,
        prefixIcon: Icon(icon),
      ),
    );
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: AdminCard(
          padding: const EdgeInsets.all(YSizes.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Store Settings", style: textTheme.titleLarge),
                const SizedBox(height: YSizes.xs),
                Text(
                  "Used by the app's checkout for every new order.",
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: YSizes.spaceBtwSections),
                field(
                  _name,
                  "Store Name",
                  Iconsax.shop,
                  SettingsCubit.validateName,
                  number: false,
                ),
                const SizedBox(height: YSizes.spaceBtwInputFields),
                field(
                  _tax,
                  "Tax Rate (%)",
                  Iconsax.percentage_circle,
                  SettingsCubit.validateRate,
                  helper: "Egypt's VAT is 14%. 0 for no tax.",
                ),
                const SizedBox(height: YSizes.spaceBtwInputFields),
                field(
                  _shipping,
                  "Shipping Fee (\$)",
                  Iconsax.ship,
                  SettingsCubit.validateMoney,
                ),
                const SizedBox(height: YSizes.spaceBtwInputFields),
                field(
                  _free,
                  "Free Shipping Over (\$)",
                  Iconsax.truck_fast,
                  SettingsCubit.validateMoney,
                  helper:
                      "Orders of this subtotal or more ship free. 0 = never.",
                ),
                const SizedBox(height: YSizes.spaceBtwItems),
                Text(_example, style: textTheme.bodyMedium),
                const SizedBox(height: YSizes.spaceBtwSections),
                BlocBuilder<SettingsCubit, SettingsState>(
                  builder: (context, state) => AppButton(
                    text: "Save Settings",
                    isLoading: state.isSaving,
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      cubit.save(
                        storeName: _name.text,
                        taxRate: _tax.text,
                        shippingFee: _shipping.text,
                        freeShippingOver: _free.text,
                      );
                    },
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
