import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/coupons/cubit/coupon_form_cubit.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';

/// Create and edit a promo code.
class CouponFormScreen extends StatefulWidget {
  const CouponFormScreen({super.key});

  @override
  State<CouponFormScreen> createState() => _CouponFormScreenState();
}

class _CouponFormScreenState extends State<CouponFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _code;
  late final TextEditingController _value;
  late final TextEditingController _minimum;
  late CouponType _type;
  late bool _active;
  DateTime? _expires;
  bool _submitted = false;

  static final _date = DateFormat("dd MMM yyyy");

  static String _number(double v) =>
      v <= 0 ? "" : v.toStringAsFixed(v % 1 == 0 ? 0 : 2);

  @override
  void initState() {
    super.initState();
    final c = context.read<CouponFormCubit>().original;
    _code = TextEditingController(text: c?.code ?? "");
    _value = TextEditingController(text: _number(c?.value ?? 0));
    _minimum = TextEditingController(text: _number(c?.minimumOrder ?? 0));
    _type = c?.type ?? CouponType.percent;
    _active = c?.active ?? true;
    _expires = c?.expiresAt;
  }

  @override
  void dispose() {
    for (final c in [_code, _value, _minimum]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expires ?? now.add(const Duration(days: 30)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _expires = picked);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CouponFormCubit>();
    final editing = cubit.isEditing;
    final textTheme = Theme.of(context).textTheme;
    final numbers = [FilteringTextInputFormatter.allow(RegExp(r"[0-9.]"))];
    return AdminLayout(
      route: AdminRoutes.coupons,
      title: editing ? "Update Coupon" : "Create Coupon",
      child: BlocConsumer<CouponFormCubit, CouponFormState>(
        listener: (context, state) {
          if (state.saved != null) {
            YLoaders.success(
              context,
              editing ? "Coupon updated" : "Coupon created",
            );
            Navigator.of(context).pop(state.saved);
          } else if (state.errorMessage.isNotEmpty) {
            YLoaders.error(context, "Not saved", message: state.errorMessage);
          }
        },
        builder: (context, state) => Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: AdminCard(
              padding: const EdgeInsets.all(YSizes.lg),
              child: Form(
                key: _formKey,
                autovalidateMode: _submitted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      editing ? "Update Coupon" : "Create New Coupon",
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: YSizes.spaceBtwSections),
                    TextFormField(
                      controller: _code,
                      enabled: !editing,
                      textCapitalization: TextCapitalization.characters,
                      validator: editing ? null : cubit.validateCode,
                      decoration: InputDecoration(
                        labelText: "Code",
                        helperMaxLines: 2,
                        helperText: editing
                            ? "A code can't change once it's made."
                            : "Customers type this at checkout, e.g. EID25",
                        prefixIcon: const Icon(Iconsax.ticket_discount),
                      ),
                    ),
                    const SizedBox(height: YSizes.spaceBtwSections),
                    SegmentedButton<CouponType>(
                      segments: const [
                        ButtonSegment(
                          value: CouponType.percent,
                          label: Text("Percent"),
                        ),
                        ButtonSegment(
                          value: CouponType.fixed,
                          label: Text("Fixed amount"),
                        ),
                      ],
                      selected: {_type},
                      onSelectionChanged: (s) =>
                          setState(() => _type = s.first),
                    ),
                    const SizedBox(height: YSizes.spaceBtwInputFields),
                    TextFormField(
                      controller: _value,
                      inputFormatters: numbers,
                      validator: (v) => CouponFormCubit.validateValue(v, _type),
                      decoration: InputDecoration(
                        labelText: _type == CouponType.percent
                            ? "Discount (%)"
                            : "Discount (\$)",
                        prefixIcon: Icon(
                          _type == CouponType.percent
                              ? Iconsax.percentage_circle
                              : Iconsax.dollar_circle,
                        ),
                      ),
                    ),
                    const SizedBox(height: YSizes.spaceBtwInputFields),
                    TextFormField(
                      controller: _minimum,
                      inputFormatters: numbers,
                      validator: CouponFormCubit.validateMinimum,
                      decoration: const InputDecoration(
                        labelText: "Minimum order (optional)",
                        prefixIcon: Icon(Iconsax.shopping_cart),
                      ),
                    ),
                    const SizedBox(height: YSizes.spaceBtwItems),
                    Row(
                      children: [
                        const Icon(Iconsax.calendar_1),
                        const SizedBox(width: YSizes.sm),
                        Expanded(
                          child: Text(
                            _expires == null
                                ? "Never expires"
                                : "Ends on ${_date.format(_expires!)}",
                            style: textTheme.bodyLarge,
                          ),
                        ),
                        TextButton(
                          onPressed: _pickDate,
                          child: Text(
                            _expires == null ? "Set end date" : "Change",
                          ),
                        ),
                        if (_expires != null)
                          IconButton(
                            tooltip: "Remove end date",
                            onPressed: () => setState(() => _expires = null),
                            icon: const Icon(Iconsax.close_circle),
                          ),
                      ],
                    ),
                    SwitchListTile(
                      value: _active,
                      contentPadding: EdgeInsets.zero,
                      title: const Text("Active"),
                      subtitle: const Text("Off: the code stops working"),
                      onChanged: (v) => setState(() => _active = v),
                    ),
                    const SizedBox(height: YSizes.spaceBtwSections),
                    AppButton(
                      text: editing ? "Update" : "Create",
                      isLoading: state.isSaving,
                      onPressed: () {
                        setState(() => _submitted = true);
                        if (!_formKey.currentState!.validate()) return;
                        cubit.save(
                          code: _code.text,
                          type: _type,
                          value: _value.text,
                          minimumOrder: _minimum.text,
                          active: _active,
                          expiresAt: _expires,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
