import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// The pictures the admin can choose from. Until the Media library
/// (uploads) is built, these are the images bundled with the app,
/// listed from the asset manifest so a new file shows up by itself.
class AdminImageLibrary {
  AdminImageLibrary._();

  static const String categoryIcons = "assets/icons/categories/";
  static const String brandIcons = "assets/icons/brands/";
  static const String banners = "assets/images/banners/";
  static const String products = "assets/images/products/";

  static Future<List<String>> list(String folder) async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    return manifest.listAssets().where((p) => p.startsWith(folder)).toList()
      ..sort();
  }
}

/// A grid of images; returns the chosen path, or null when cancelled.
Future<String?> pickImage(
  BuildContext context, {
  required String folder,
  required String title,
  String? current,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 520,
        height: 380,
        child: FutureBuilder<List<String>>(
          future: AdminImageLibrary.list(folder),
          builder: (context, snapshot) {
            final images = snapshot.data;
            if (images == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (images.isEmpty) {
              return const Center(child: Text("No images available"));
            }
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 120,
                mainAxisSpacing: YSizes.sm,
                crossAxisSpacing: YSizes.sm,
              ),
              itemCount: images.length,
              itemBuilder: (context, index) {
                final path = images[index];
                final selected = path == current;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: path.split("/").last,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                    onTap: () => Navigator.of(context).pop(path),
                    child: Container(
                      padding: const EdgeInsets.all(YSizes.sm),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          YSizes.cardRadiusMd,
                        ),
                        border: Border.all(
                          color: selected
                              ? YAppColors.primary
                              : YAppColors.grey,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Image(
                        image: AppImage.provider(path),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),
      ],
    ),
  );
}

/// A form field that shows the chosen picture and opens [pickImage].
class ImageChooserField extends StatelessWidget {
  final String label;
  final String value;
  final String folder;
  final ValueChanged<String> onChanged;
  final double previewHeight;
  final String? errorText;

  const ImageChooserField({
    super.key,
    required this.label,
    required this.value,
    required this.folder,
    required this.onChanged,
    this.previewHeight = 96,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: YSizes.sm),
        Row(
          children: [
            Container(
              width: previewHeight * 1.6,
              height: previewHeight,
              padding: const EdgeInsets.all(YSizes.sm),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                border: Border.all(
                  color: errorText == null ? YAppColors.grey : YAppColors.error,
                ),
              ),
              child: value.isEmpty
                  ? const Center(child: Text("No image"))
                  : Image(image: AppImage.provider(value), fit: BoxFit.contain),
            ),
            const SizedBox(width: YSizes.spaceBtwItems),
            Flexible(
              child: OutlinedButton(
                onPressed: () async {
                  final path = await pickImage(
                    context,
                    folder: folder,
                    title: label,
                    current: value,
                  );
                  if (path != null) onChanged(path);
                },
                child: Text(value.isEmpty ? "Choose image" : "Change image"),
              ),
            ),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: YSizes.xs),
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
