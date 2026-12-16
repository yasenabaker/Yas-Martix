import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/chips/app_filter_chip.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_breakpoints.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/products/cubit/product_form_cubit.dart';
import 'package:yas_martix/admin/features/products/presentation/widgets/product_images_field.dart';
import 'package:yas_martix/admin/features/products/presentation/widgets/variations_editor.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_variation_model.dart';

/// Create and edit a product (course videos 100-103). Desktop: details on
/// the left, pictures / brand / categories / visibility on the right, as
/// in the course. Smaller screens stack the cards.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _price;
  late final TextEditingController _salePrice;
  late final TextEditingController _stock;
  late bool _variable;
  late List<String> _colors;
  late List<String> _sizes;
  late List<ProductVariationModel> _variations;
  late List<String> _images;
  String? _brandId;
  late Set<String> _categoryIds;
  late bool _featured;
  late bool _published;
  bool _submitted = false;

  static String _money(double value) =>
      value <= 0 ? "" : value.toStringAsFixed(value % 1 == 0 ? 0 : 2);

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ProductFormCubit>();
    final p = cubit.original;
    _title = TextEditingController(text: p?.title ?? "");
    _description = TextEditingController(text: p?.description ?? "");
    _price = TextEditingController(text: _money(p?.price ?? 0));
    _salePrice = TextEditingController(text: _money(p?.salePrice ?? 0));
    _stock = TextEditingController(text: p == null ? "" : "${p.stock}");
    _variable = p?.isVariable ?? false;
    _colors = [...?p?.colors];
    _sizes = [...?p?.sizes];
    _variations = p?.isVariable == true
        ? [...p!.variations]
        : ProductFormCubit.generateVariations(colors: _colors, sizes: _sizes);
    _images = [...?p?.images];
    _brandId = cubit.brands.any((b) => b.id == p?.brandId) ? p!.brandId : null;
    _categoryIds = {...?p?.categoryIds};
    _featured = p?.isFeatured ?? false;
    _published = p?.isPublished ?? true;
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _price, _salePrice, _stock]) {
      c.dispose();
    }
    super.dispose();
  }

  ProductInput get _input => ProductInput(
    title: _title.text,
    description: _description.text,
    isVariable: _variable,
    price: _price.text,
    salePrice: _salePrice.text,
    stock: _stock.text,
    variations: _variations,
    images: _images,
    brandId: _brandId ?? "",
    categoryIds: _categoryIds,
    isFeatured: _featured,
    isPublished: _published,
  );

  void _save() {
    setState(() => _submitted = true);
    _formKey.currentState!.validate();
    context.read<ProductFormCubit>().save(_input);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductFormCubit>();
    final editing = cubit.isEditing;
    final desktop = AdminBreakpoints.isDesktop(context);
    return AdminLayout(
      route: AdminRoutes.products,
      title: editing ? "Update Product" : "Create Product",
      // Discard / Save stay in view at the bottom, as in the course.
      bottomBar: BlocBuilder<ProductFormCubit, ProductFormState>(
        builder: (context, state) {
          final discard = OutlinedButton(
            onPressed: state.isSaving
                ? null
                : () => Navigator.of(context).pop(),
            child: const Text("Discard"),
          );
          final save = AppButton(
            text: editing ? "Save Changes" : "Add Product",
            isLoading: state.isSaving,
            onPressed: _save,
          );
          // Phones: the two buttons share one row.
          return AdminBreakpoints.isMobile(context)
              ? Row(
                  children: [
                    Expanded(child: discard),
                    const SizedBox(width: YSizes.spaceBtwItems),
                    Expanded(child: save),
                  ],
                )
              : Row(
                  children: [
                    const Spacer(),
                    SizedBox(width: 160, child: discard),
                    const SizedBox(width: YSizes.spaceBtwItems),
                    SizedBox(width: 200, child: save),
                  ],
                );
        },
      ),
      child: BlocConsumer<ProductFormCubit, ProductFormState>(
        listener: (context, state) {
          if (state.saved != null) {
            YLoaders.success(
              context,
              editing ? "Product updated" : "Product created",
            );
            Navigator.of(context).pop(state.saved);
          } else if (state.errorMessage.isNotEmpty) {
            YLoaders.error(context, "Not saved", message: state.errorMessage);
          }
        },
        builder: (context, state) {
          final main = [_basicInfo(context), _pricing(context)];
          final side = [
            _thumbnailCard(context),
            _imagesCard(context),
            _brandAndCategories(context),
            _visibility(context),
          ];
          return Form(
            key: _formKey,
            autovalidateMode: _submitted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (desktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _stack(main)),
                      const SizedBox(width: YSizes.spaceBtwSections),
                      Expanded(child: _stack(side)),
                    ],
                  )
                else
                  _stack([...main, ...side]),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _stack(List<Widget> cards) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < cards.length; i++) ...[
        if (i > 0) const SizedBox(height: YSizes.spaceBtwSections),
        cards[i],
      ],
    ],
  );

  Widget _card(BuildContext context, String title, List<Widget> children) =>
      AdminCard(
        padding: const EdgeInsets.all(YSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: YSizes.spaceBtwItems),
            ...children,
          ],
        ),
      );

  Widget _money2(
    TextEditingController controller,
    String label,
    String? Function(String?) validator, {
    bool whole = false,
    IconData icon = Iconsax.dollar_circle,
  }) => TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: TextInputType.numberWithOptions(decimal: !whole),
    inputFormatters: [
      FilteringTextInputFormatter.allow(
        whole ? RegExp(r"[0-9]") : RegExp(r"[0-9.]"),
      ),
    ],
    decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
  );

  Widget _basicInfo(BuildContext context) =>
      _card(context, "Basic Information", [
        TextFormField(
          controller: _title,
          validator: ProductFormCubit.validateTitle,
          decoration: const InputDecoration(
            labelText: "Product Title",
            prefixIcon: Icon(Iconsax.box),
          ),
        ),
        const SizedBox(height: YSizes.spaceBtwInputFields),
        TextFormField(
          controller: _description,
          validator: ProductFormCubit.validateDescription,
          minLines: 4,
          maxLines: 8,
          maxLength: 5000,
          decoration: const InputDecoration(
            labelText: "Product Description",
            alignLabelWithHint: true,
          ),
        ),
      ]);

  Widget _pricing(BuildContext context) {
    final mobile = AdminBreakpoints.isMobile(context);
    final priceFields = [
      _money2(_price, "Price", ProductFormCubit.validatePrice),
      _money2(
        _salePrice,
        "Discounted Price (optional)",
        (v) => ProductFormCubit.validateSalePrice(v, _price.text),
      ),
      if (!_variable)
        _money2(
          _stock,
          "Stock",
          ProductFormCubit.validateStock,
          whole: true,
          icon: Iconsax.chart,
        ),
    ];
    return _card(context, "Stock & Pricing", [
      RadioGroup<bool>(
        groupValue: _variable,
        onChanged: (v) => setState(() => _variable = v ?? false),
        child: Wrap(
          spacing: YSizes.spaceBtwItems,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text("Product Type", style: Theme.of(context).textTheme.titleSmall),
            for (final (value, label) in const [
              (false, "Single"),
              (true, "Variable"),
            ])
              InkWell(
                onTap: () => setState(() => _variable = value),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<bool>(value: value),
                    Text(label),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: YSizes.sm),
      Text(
        _variable
            ? "Each colour / size has its own stock. The price below is "
                  "used unless a variation sets its own."
            : "One price and one stock for the whole product.",
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: YSizes.spaceBtwItems),
      if (mobile) ...[
        for (final f in priceFields) ...[
          f,
          const SizedBox(height: YSizes.spaceBtwInputFields),
        ],
      ] else
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < priceFields.length; i++) ...[
              if (i > 0) const SizedBox(width: YSizes.spaceBtwItems),
              Expanded(child: priceFields[i]),
            ],
          ],
        ),
      if (_variable) ...[
        const SizedBox(height: YSizes.spaceBtwSections),
        VariationsEditor(
          colors: _colors,
          sizes: _sizes,
          variations: _variations,
          showErrors: _submitted,
          onChanged: (colors, sizes, variations) => setState(() {
            _colors = colors;
            _sizes = sizes;
            _variations = variations;
          }),
        ),
      ],
    ]);
  }

  Widget _thumbnailCard(BuildContext context) =>
      _card(context, "Product Thumbnail", [
        ProductThumbnailField(
          images: _images,
          errorText: _submitted && _images.isEmpty
              ? "Add the thumbnail."
              : null,
          onChanged: (images) => setState(() => _images = images),
        ),
      ]);

  Widget _imagesCard(BuildContext context) =>
      _card(context, "All Product Images", [
        ProductImagesField(
          images: _images,
          maxImages: ProductFormCubit.maxImages,
          onChanged: (images) => setState(() => _images = images),
        ),
      ]);

  Widget _brandAndCategories(BuildContext context) {
    final cubit = context.read<ProductFormCubit>();
    final textTheme = Theme.of(context).textTheme;
    return _card(context, "Brand & Categories", [
      DropdownButtonFormField<String>(
        initialValue: _brandId,
        isExpanded: true,
        icon: const Icon(Iconsax.arrow_down_1),
        decoration: const InputDecoration(
          labelText: "Brand",
          prefixIcon: Icon(Iconsax.shop),
        ),
        validator: (v) => v == null ? "Choose a brand." : null,
        items: [
          for (final b in cubit.brands)
            DropdownMenuItem(value: b.id, child: Text(b.name)),
        ],
        onChanged: (v) => setState(() => _brandId = v),
      ),
      const SizedBox(height: YSizes.spaceBtwSections),
      Text("Categories", style: textTheme.labelLarge),
      const SizedBox(height: YSizes.sm),
      Wrap(
        spacing: YSizes.sm,
        runSpacing: YSizes.sm,
        children: [
          for (final c in cubit.categories)
            AppFilterChip(
              label: c.name,
              selected: _categoryIds.contains(c.id),
              onSelected: (on) => setState(
                () => on ? _categoryIds.add(c.id) : _categoryIds.remove(c.id),
              ),
            ),
        ],
      ),
      if (_submitted && _categoryIds.isEmpty) ...[
        const SizedBox(height: YSizes.sm),
        Text(
          "Choose at least one category.",
          style: textTheme.bodySmall!.copyWith(color: YAppColors.error),
        ),
      ],
    ]);
  }

  Widget _visibility(BuildContext context) => _card(context, "Visibility", [
    RadioGroup<bool>(
      groupValue: _published,
      onChanged: (v) => setState(() => _published = v ?? true),
      child: const Column(
        children: [
          RadioListTile<bool>(
            value: true,
            contentPadding: EdgeInsets.zero,
            title: Text("Published"),
            subtitle: Text("Shown in the store"),
          ),
          RadioListTile<bool>(
            value: false,
            contentPadding: EdgeInsets.zero,
            title: Text("Hidden"),
            subtitle: Text("Kept here, not shown to customers"),
          ),
        ],
      ),
    ),
    CheckboxListTile(
      value: _featured,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: const Text("Featured"),
      subtitle: const Text("Shown in the app's popular products"),
      onChanged: (v) => setState(() => _featured = v ?? false),
    ),
  ]);
}
