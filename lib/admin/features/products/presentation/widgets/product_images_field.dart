import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/media/image_picker_dialog.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// "Product Thumbnail" (course video 101): one picture, picked from the
/// media sheet. The product keeps one list of pictures, the thumbnail
/// first, so the two cards can never disagree.
class ProductThumbnailField extends StatelessWidget {
  final List<String> images;
  final ValueChanged<List<String>> onChanged;
  final String? errorText;

  const ProductThumbnailField({
    super.key,
    required this.images,
    required this.onChanged,
    this.errorText,
  });

  Future<void> _pick(BuildContext context) async {
    final path = await pickImage(
      context,
      folder: AdminImageLibrary.products,
      title: "Product Thumbnail",
      current: images.isEmpty ? null : images.first,
    );
    if (path == null) return;
    onChanged([
      path,
      for (final p in images.skip(1))
        if (p != path) p,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final thumbnail = images.isEmpty ? null : images.first;
    return Column(
      children: [
        Container(
          height: 200,
          width: double.infinity,
          padding: const EdgeInsets.all(YSizes.md),
          decoration: BoxDecoration(
            color: YAppColors.light,
            borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
            border: Border.all(
              color: errorText == null ? YAppColors.grey : YAppColors.error,
            ),
          ),
          child: thumbnail == null
              ? const Icon(Iconsax.image, size: 64, color: YAppColors.darkGrey)
              : Image(image: AppImage.provider(thumbnail)),
        ),
        const SizedBox(height: YSizes.spaceBtwItems),
        Semantics(
          button: true,
          label: "Add image",
          excludeSemantics: true,
          child: SizedBox(
            width: 200,
            child: OutlinedButton(
              onPressed: () => _pick(context),
              child: Text(thumbnail == null ? "Add Thumbnail" : "Change"),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: YSizes.sm),
          Text(
            errorText!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall!.copyWith(color: YAppColors.error),
          ),
        ],
      ],
    );
  }
}

/// "All Product Images": the pictures after the thumbnail. "+" opens the
/// media sheet with them ticked, so several can be added or unticked at
/// once, as in the course.
class ProductImagesField extends StatelessWidget {
  final List<String> images;
  final ValueChanged<List<String>> onChanged;
  final int maxImages;

  const ProductImagesField({
    super.key,
    required this.images,
    required this.onChanged,
    required this.maxImages,
  });

  List<String> get _extras => images.skip(1).toList();

  Future<void> _pick(BuildContext context) async {
    final picked = await pickImages(
      context,
      folder: AdminImageLibrary.products,
      title: "All Product Images",
      selected: _extras,
    );
    if (picked == null) return;
    final thumbnail = images.isEmpty ? <String>[] : [images.first];
    onChanged(
      [
        ...thumbnail,
        for (final p in picked)
          if (!thumbnail.contains(p)) p,
      ].take(maxImages).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final extras = _extras;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: YSizes.sm,
          runSpacing: YSizes.sm,
          children: [
            for (final path in extras)
              _Tile(
                path: path,
                onRemove: () => onChanged([...images]..remove(path)),
                onMakeThumbnail: () => onChanged([
                  path,
                  for (final p in images)
                    if (p != path) p,
                ]),
              ),
            if (images.isNotEmpty && images.length < maxImages)
              Semantics(
                button: true,
                label: "Add more images",
                child: InkWell(
                  onTap: () => _pick(context),
                  borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                      border: Border.all(color: YAppColors.grey),
                    ),
                    child: const Icon(Iconsax.add),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: YSizes.sm),
        Text(
          images.isEmpty
              ? "Add the thumbnail first."
              : "Up to $maxImages pictures with the thumbnail. Tap a "
                    "picture to make it the thumbnail.",
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final String path;
  final VoidCallback onRemove;
  final VoidCallback onMakeThumbnail;

  const _Tile({
    required this.path,
    required this.onRemove,
    required this.onMakeThumbnail,
  });

  @override
  Widget build(BuildContext context) {
    final name = path.split("/").last;
    return Stack(
      children: [
        Semantics(
          button: true,
          label: "Make $name the thumbnail",
          child: InkWell(
            onTap: onMakeThumbnail,
            borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
            child: Container(
              width: 80,
              height: 80,
              padding: const EdgeInsets.all(YSizes.sm),
              decoration: BoxDecoration(
                color: YAppColors.light,
                borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                border: Border.all(color: YAppColors.grey),
              ),
              child: Image(image: AppImage.provider(path), fit: BoxFit.contain),
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: IconButton(
            tooltip: "Remove $name",
            visualDensity: VisualDensity.compact,
            iconSize: 16,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: YAppColors.error,
            ),
            onPressed: onRemove,
            icon: const Icon(Iconsax.close_circle),
          ),
        ),
      ],
    );
  }
}
