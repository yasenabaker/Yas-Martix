import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/media/image_picker_dialog.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// The product's pictures (course video 101). The course keeps the
/// thumbnail and the extra images in two fields; here they are one list
/// and the first picture is the thumbnail, so the two can never point at
/// different products' pictures. Tap a picture to make it the thumbnail.
class ProductImagesField extends StatelessWidget {
  final List<String> images;
  final ValueChanged<List<String>> onChanged;
  final int maxImages;
  final String? errorText;

  const ProductImagesField({
    super.key,
    required this.images,
    required this.onChanged,
    required this.maxImages,
    this.errorText,
  });

  Future<void> _add(BuildContext context) async {
    final path = await pickImage(
      context,
      folder: AdminImageLibrary.products,
      title: "Choose a product image",
    );
    if (path != null && !images.contains(path)) onChanged([...images, path]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: YSizes.sm,
          runSpacing: YSizes.sm,
          children: [
            for (var i = 0; i < images.length; i++)
              _Tile(
                path: images[i],
                isThumbnail: i == 0,
                onTap: i == 0
                    ? null
                    : () => onChanged([
                        images[i],
                        for (var j = 0; j < images.length; j++)
                          if (j != i) images[j],
                      ]),
                onRemove: () => onChanged([...images]..removeAt(i)),
              ),
            if (images.length < maxImages)
              Semantics(
                button: true,
                label: "Add image",
                child: InkWell(
                  onTap: () => _add(context),
                  borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                      border: Border.all(
                        color: errorText == null
                            ? YAppColors.grey
                            : YAppColors.error,
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Iconsax.gallery_add),
                        SizedBox(height: YSizes.xs),
                        Text("Add"),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: YSizes.sm),
        Text(
          errorText ??
              "The first picture is the thumbnail. Tap another to make it "
                  "the thumbnail. Up to $maxImages.",
          style: theme.textTheme.bodySmall!.copyWith(
            color: errorText == null ? null : YAppColors.error,
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final String path;
  final bool isThumbnail;
  final VoidCallback? onTap;
  final VoidCallback onRemove;

  const _Tile({
    required this.path,
    required this.isThumbnail,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final name = path.split("/").last;
    return Stack(
      children: [
        Semantics(
          button: onTap != null,
          label: isThumbnail ? "Thumbnail $name" : "Make $name the thumbnail",
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
            child: Container(
              width: 96,
              height: 96,
              padding: const EdgeInsets.all(YSizes.sm),
              decoration: BoxDecoration(
                color: YAppColors.light,
                borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                border: Border.all(
                  color: isThumbnail ? YAppColors.primary : YAppColors.grey,
                  width: isThumbnail ? 2 : 1,
                ),
              ),
              child: Image(image: AppImage.provider(path), fit: BoxFit.contain),
            ),
          ),
        ),
        if (isThumbnail)
          Positioned(
            left: 6,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: YAppColors.primary,
                borderRadius: BorderRadius.circular(YSizes.borderRadiusSm),
              ),
              child: const Text(
                "Thumbnail",
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        Positioned(
          right: 2,
          top: 2,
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
