import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/media/image_picker_dialog.dart';
import 'package:yas_martix/admin/features/products/cubit/product_form_cubit.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_variation_model.dart';
import 'package:yas_martix/core/helpers/app_image.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

/// Colours and sizes of a variable product, then one row per combination
/// with its stock, optional price and optional picture (course videos
/// 102-103).
class VariationsEditor extends StatefulWidget {
  final List<String> colors;
  final List<String> sizes;
  final List<ProductVariationModel> variations;
  final void Function(
    List<String> colors,
    List<String> sizes,
    List<ProductVariationModel> variations,
  )
  onChanged;
  final bool showErrors;

  const VariationsEditor({
    super.key,
    required this.colors,
    required this.sizes,
    required this.variations,
    required this.onChanged,
    this.showErrors = false,
  });

  /// The colours the app can draw as swatches.
  static const List<String> colorOptions = [
    "Black",
    "White",
    "Grey",
    "Red",
    "Pink",
    "Purple",
    "Blue",
    "Teal",
    "Green",
    "Yellow",
  ];

  @override
  State<VariationsEditor> createState() => _VariationsEditorState();
}

class _VariationsEditorState extends State<VariationsEditor> {
  final _size = TextEditingController();

  @override
  void dispose() {
    _size.dispose();
    super.dispose();
  }

  void _setOptions(List<String> colors, List<String> sizes) {
    widget.onChanged(
      colors,
      sizes,
      ProductFormCubit.generateVariations(
        colors: colors,
        sizes: sizes,
        existing: widget.variations,
      ),
    );
  }

  void _addSize() {
    final size = _size.text.trim();
    if (size.isEmpty || widget.sizes.contains(size)) return;
    _size.clear();
    _setOptions(widget.colors, [...widget.sizes, size]);
  }

  void _update(int index, ProductVariationModel variation) {
    final list = [...widget.variations]..[index] = variation;
    widget.onChanged(widget.colors, widget.sizes, list);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorChoices = {
      ...VariationsEditor.colorOptions,
      ...widget.colors,
    }.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Colors", style: textTheme.labelLarge),
        const SizedBox(height: YSizes.sm),
        Wrap(
          spacing: YSizes.sm,
          runSpacing: YSizes.sm,
          children: [
            for (final color in colorChoices)
              FilterChip(
                avatar: YHelperFunctions.getColor(color) == null
                    ? null
                    : CircleAvatar(
                        backgroundColor: YHelperFunctions.getColor(color),
                        child: const SizedBox.shrink(),
                      ),
                label: Text(color),
                selected: widget.colors.contains(color),
                onSelected: (on) => _setOptions(
                  on
                      ? [...widget.colors, color]
                      : [
                          for (final c in widget.colors)
                            if (c != color) c,
                        ],
                  widget.sizes,
                ),
              ),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwSections),
        Text("Sizes", style: textTheme.labelLarge),
        const SizedBox(height: YSizes.sm),
        Wrap(
          spacing: YSizes.sm,
          runSpacing: YSizes.sm,
          children: [
            for (final size in widget.sizes)
              InputChip(
                label: Text(size),
                deleteButtonTooltipMessage: "Remove $size",
                onDeleted: () => _setOptions(widget.colors, [
                  for (final s in widget.sizes)
                    if (s != size) s,
                ]),
              ),
          ],
        ),
        const SizedBox(height: YSizes.sm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _size,
                onSubmitted: (_) => _addSize(),
                decoration: const InputDecoration(
                  labelText: "Add a size (e.g. EU 42, M, 128 GB)",
                  prefixIcon: Icon(Iconsax.ruler),
                ),
              ),
            ),
            const SizedBox(width: YSizes.sm),
            IconButton.filled(
              tooltip: "Add size",
              onPressed: _addSize,
              icon: const Icon(Iconsax.add),
            ),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwSections),
        Text(
          "Variations (${widget.variations.length})",
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: YSizes.xs),
        Text(
          "Leave a price empty to use the product's price.",
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: YSizes.sm),
        if (widget.variations.isEmpty)
          Text(
            "Choose colours and/or sizes to create the variations.",
            style: textTheme.bodyMedium!.copyWith(
              color: widget.showErrors ? YAppColors.error : null,
            ),
          ),
        for (var i = 0; i < widget.variations.length; i++)
          _VariationRow(
            // Keyed by the combination: rows keep their typed values when
            // other rows come and go.
            key: ValueKey(widget.variations[i].label),
            variation: widget.variations[i],
            onChanged: (v) => _update(i, v),
          ),
      ],
    );
  }
}

class _VariationRow extends StatelessWidget {
  final ProductVariationModel variation;
  final ValueChanged<ProductVariationModel> onChanged;

  const _VariationRow({
    super.key,
    required this.variation,
    required this.onChanged,
  });

  static String _text(double value) =>
      value <= 0 ? "" : value.toStringAsFixed(value % 1 == 0 ? 0 : 2);

  @override
  Widget build(BuildContext context) {
    final v = variation;
    Widget number(
      String label,
      String initial,
      ValueChanged<String> changed, {
      bool whole = false,
    }) => SizedBox(
      width: 120,
      child: TextFormField(
        initialValue: initial,
        keyboardType: TextInputType.numberWithOptions(decimal: !whole),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            whole ? RegExp(r"[0-9]") : RegExp(r"[0-9.]"),
          ),
        ],
        decoration: InputDecoration(labelText: label, isDense: true),
        onChanged: changed,
      ),
    );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: YSizes.sm),
      padding: const EdgeInsets.all(YSizes.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
        border: Border.all(color: YAppColors.grey.withValues(alpha: 0.6)),
      ),
      child: Wrap(
        spacing: YSizes.sm,
        runSpacing: YSizes.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            button: true,
            label: "Picture for ${v.label}",
            child: InkWell(
              onTap: () async {
                final path = await pickImage(
                  context,
                  folder: AdminImageLibrary.products,
                  title: "Picture for ${v.label}",
                  current: v.image,
                );
                if (path != null) onChanged(v.copyWith(image: path));
              },
              child: Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(YSizes.xs),
                decoration: BoxDecoration(
                  color: YAppColors.light,
                  borderRadius: BorderRadius.circular(YSizes.borderRadiusMd),
                ),
                child: v.image.isEmpty
                    ? const Icon(
                        Iconsax.gallery_add,
                        color: YAppColors.darkGrey,
                      )
                    : Image(image: AppImage.provider(v.image)),
              ),
            ),
          ),
          SizedBox(
            width: 140,
            child: Text(v.label, style: Theme.of(context).textTheme.titleSmall),
          ),
          number(
            "Stock",
            "${v.stock}",
            (t) => onChanged(v.copyWith(stock: int.tryParse(t) ?? 0)),
            whole: true,
          ),
          number(
            "Price",
            _text(v.price),
            (t) => onChanged(v.copyWith(price: double.tryParse(t) ?? 0)),
          ),
          number(
            "Sale price",
            _text(v.salePrice),
            (t) => onChanged(v.copyWith(salePrice: double.tryParse(t) ?? 0)),
          ),
        ],
      ),
    );
  }
}
