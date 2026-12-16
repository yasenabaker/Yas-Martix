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

/// The two attributes a product can vary by (course video 102).
enum _Attribute {
  color("Color"),
  size("Size");

  final String label;
  const _Attribute(this.label);
}

class _VariationsEditorState extends State<VariationsEditor> {
  final _values = TextEditingController();
  _Attribute? _attribute;
  String? _error;

  @override
  void dispose() {
    _values.dispose();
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

  /// "Green | Black | Red" → three values, as in the course. Colours must
  /// be ones the app can draw; repeats are ignored.
  void _add() {
    final attribute = _attribute;
    final values = {
      for (final v in _values.text.split("|"))
        if (v.trim().isNotEmpty) v.trim(),
    }.toList();
    if (attribute == null) {
      setState(() => _error = "Choose Color or Size first.");
      return;
    }
    if (values.isEmpty) {
      setState(() => _error = "Type the values, separated by |");
      return;
    }
    if (attribute == _Attribute.color) {
      final known = <String>[];
      final unknown = <String>[];
      for (final v in values) {
        final match = VariationsEditor.colorOptions.where(
          (c) => c.toLowerCase() == v.toLowerCase(),
        );
        match.isEmpty ? unknown.add(v) : known.add(match.first);
      }
      if (unknown.isNotEmpty) {
        setState(
          () => _error =
              "The app can't show ${unknown.join(", ")}. Colours: "
              "${VariationsEditor.colorOptions.join(", ")}.",
        );
        return;
      }
      _setOptions({...widget.colors, ...known}.toList(), widget.sizes);
    } else {
      final sizes = {...widget.sizes, ...values}.toList();
      if (sizes.any((s) => s.length > 20)) {
        setState(() => _error = "A size can be 20 characters at most.");
        return;
      }
      _setOptions(widget.colors, sizes);
    }
    _values.clear();
    setState(() => _error = null);
  }

  void _update(int index, ProductVariationModel variation) {
    final list = [...widget.variations]..[index] = variation;
    widget.onChanged(widget.colors, widget.sizes, list);
  }

  Future<void> _removeAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text("Remove Variations"),
        content: const Text(
          "All attributes and variations of this product, with their "
          "stock and prices, will be removed.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text("Cancel"),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: YAppColors.error),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text("Remove"),
          ),
        ],
      ),
    );
    if (ok == true) widget.onChanged(const [], const [], const []);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final mobile = MediaQuery.sizeOf(context).width < 600;
    final nameField = DropdownButtonFormField<_Attribute>(
      initialValue: _attribute,
      isExpanded: true,
      icon: const Icon(Iconsax.arrow_down_1),
      decoration: const InputDecoration(labelText: "Attribute Name"),
      items: [
        for (final a in _Attribute.values)
          DropdownMenuItem(value: a, child: Text(a.label)),
      ],
      onChanged: (a) => setState(() => _attribute = a),
    );
    final valuesField = TextField(
      controller: _values,
      onSubmitted: (_) => _add(),
      decoration: InputDecoration(
        labelText: "Attributes",
        hintText: _attribute == _Attribute.size
            ? "e.g. 30 | 32 | 34"
            : "e.g. Green | Black | Red",
        errorText: _error,
        errorMaxLines: 3,
      ),
    );
    final addButton = SizedBox(
      width: 120,
      child: ElevatedButton.icon(
        onPressed: _add,
        icon: const Icon(Iconsax.add),
        label: const Text("Add"),
      ),
    );
    final attributes = [
      if (widget.colors.isNotEmpty) ("Color", widget.colors, true),
      if (widget.sizes.isNotEmpty) ("Size", widget.sizes, false),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Add Product Attributes", style: textTheme.titleMedium),
        const SizedBox(height: YSizes.spaceBtwItems),
        if (mobile) ...[
          nameField,
          const SizedBox(height: YSizes.spaceBtwInputFields),
          valuesField,
          const SizedBox(height: YSizes.spaceBtwInputFields),
          addButton,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: nameField),
              const SizedBox(width: YSizes.spaceBtwItems),
              Expanded(flex: 2, child: valuesField),
              const SizedBox(width: YSizes.spaceBtwItems),
              addButton,
            ],
          ),
        const SizedBox(height: YSizes.spaceBtwSections),
        Text("All Attributes", style: textTheme.titleMedium),
        const SizedBox(height: YSizes.sm),
        if (attributes.isEmpty)
          Text(
            "No attributes yet. Add colours and/or sizes above.",
            style: textTheme.bodyMedium,
          ),
        for (final (name, values, isColor) in attributes)
          Container(
            margin: const EdgeInsets.only(bottom: YSizes.sm),
            padding: const EdgeInsets.symmetric(
              horizontal: YSizes.md,
              vertical: YSizes.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
              border: Border.all(color: YAppColors.grey.withValues(alpha: 0.6)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(name, style: textTheme.titleSmall),
                ),
                Expanded(
                  child: Wrap(
                    spacing: YSizes.xs,
                    runSpacing: YSizes.xs,
                    children: [
                      for (final value in values)
                        InputChip(
                          avatar:
                              !isColor ||
                                  YHelperFunctions.getColor(value) == null
                              ? null
                              : CircleAvatar(
                                  backgroundColor: YHelperFunctions.getColor(
                                    value,
                                  ),
                                  child: const SizedBox.shrink(),
                                ),
                          label: Text(value),
                          deleteButtonTooltipMessage: "Remove $value",
                          onDeleted: () => _setOptions(
                            [
                              for (final c in widget.colors)
                                if (!isColor || c != value) c,
                            ],
                            [
                              for (final s in widget.sizes)
                                if (isColor || s != value) s,
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: "Remove $name",
                  color: YAppColors.error,
                  onPressed: () => _setOptions(
                    isColor ? const [] : widget.colors,
                    isColor ? widget.sizes : const [],
                  ),
                  icon: const Icon(Iconsax.trash),
                ),
              ],
            ),
          ),
        const SizedBox(height: YSizes.spaceBtwSections),
        Wrap(
          spacing: YSizes.spaceBtwItems,
          runSpacing: YSizes.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              "Variations (${widget.variations.length})",
              style: textTheme.titleMedium,
            ),
            if (widget.variations.isNotEmpty)
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: YAppColors.error),
                onPressed: _removeAll,
                icon: const Icon(Iconsax.trash),
                label: const Text("Remove Variations"),
              ),
          ],
        ),
        const SizedBox(height: YSizes.xs),
        Text(
          "Made from the attributes, one per combination. Leave a price "
          "empty to use the product's price.",
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: YSizes.sm),
        if (widget.variations.isEmpty)
          Text(
            "Add attributes to create the variations.",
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
            initiallyExpanded: i == 0,
            onChanged: (v) => _update(i, v),
          ),
      ],
    );
  }
}

/// One variation, folded as in the course: the title shows the
/// combination and its stock; open it for picture, stock and prices.
class _VariationRow extends StatelessWidget {
  final ProductVariationModel variation;
  final bool initiallyExpanded;
  final ValueChanged<ProductVariationModel> onChanged;

  const _VariationRow({
    super.key,
    required this.variation,
    required this.onChanged,
    this.initiallyExpanded = false,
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
      width: 140,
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

    final border = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
      side: BorderSide(color: YAppColors.grey.withValues(alpha: 0.6)),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: YSizes.sm),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        maintainState: true,
        shape: border,
        collapsedShape: border,
        tilePadding: const EdgeInsets.symmetric(horizontal: YSizes.md),
        childrenPadding: const EdgeInsets.fromLTRB(
          YSizes.md,
          0,
          YSizes.md,
          YSizes.md,
        ),
        expandedAlignment: Alignment.centerLeft,
        title: Text(v.label, style: Theme.of(context).textTheme.titleSmall),
        subtitle: Text(
          v.stock == 0 ? "Out of stock" : "Stock ${v.stock}",
          style: Theme.of(context).textTheme.labelMedium!.copyWith(
            color: v.stock == 0 ? YAppColors.error : null,
          ),
        ),
        children: [
          Wrap(
            spacing: YSizes.spaceBtwItems,
            runSpacing: YSizes.spaceBtwItems,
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
                  borderRadius: BorderRadius.circular(YSizes.borderRadiusMd),
                  child: Container(
                    width: 72,
                    height: 72,
                    padding: const EdgeInsets.all(YSizes.xs),
                    decoration: BoxDecoration(
                      color: YAppColors.light,
                      borderRadius: BorderRadius.circular(
                        YSizes.borderRadiusMd,
                      ),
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
                "Discounted Price",
                _text(v.salePrice),
                (t) =>
                    onChanged(v.copyWith(salePrice: double.tryParse(t) ?? 0)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
