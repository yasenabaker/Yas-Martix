import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/data/repositories/media/media_repository.dart';
import 'package:yas_martix/core/helpers/app_image.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// The pictures the admin can choose from. Until the Media library
/// (uploads) is built, these are the images bundled with the app,
/// listed from the asset manifest so a new file shows up by itself.
class AdminImageLibrary {
  AdminImageLibrary._();

  static const String categoryIcons = "assets/icons/categories/";
  static const String brandIcons = "assets/icons/brands/";
  static const String banners = "assets/images/banners/";
  static const String products = "assets/images/products/";

  /// The Media library folder that matches a bundled folder.
  static MediaFolder mediaFolderOf(String folder) => switch (folder) {
    categoryIcons => MediaFolder.categories,
    brandIcons => MediaFolder.brands,
    banners => MediaFolder.banners,
    _ => MediaFolder.products,
  };

  static Future<List<String>> list(String folder) async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    return manifest.listAssets().where((p) => p.startsWith(folder)).toList()
      ..sort();
  }
}

/// A grid of images; returns the chosen path, or null when cancelled.
///
/// Two tabs: the Media library (pictures uploaded to Cloudinary into the
/// matching folder) and the pictures bundled with the app. The library
/// opens first once uploads are set up.
Future<String?> pickImage(
  BuildContext context, {
  required String folder,
  required String title,
  String? current,
}) {
  final media = context.read<MediaRepository>();
  final mediaFolder = AdminImageLibrary.mediaFolderOf(folder);
  return showDialog<String>(
    context: context,
    builder: (context) => DefaultTabController(
      length: 2,
      initialIndex: media.canUpload ? 0 : 1,
      child: AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 560,
          height: 420,
          child: Column(
            children: [
              const TabBar(
                tabs: [
                  Tab(text: "Media library"),
                  Tab(text: "App images"),
                ],
              ),
              const SizedBox(height: YSizes.sm),
              Expanded(
                child: TabBarView(
                  children: [
                    FutureBuilder<List<String>>(
                      future: media.fetchAll().then(
                        (items) => [
                          for (final m in items)
                            if (m.folder == mediaFolder) m.url,
                        ],
                      ),
                      builder: (context, snapshot) => _grid(
                        context,
                        snapshot,
                        current,
                        empty: media.canUpload
                            ? "No ${mediaFolder.label.toLowerCase()} pictures "
                                  "uploaded yet. Upload them on the Media page."
                            : "Uploads are not set up yet (see the Media page).",
                      ),
                    ),
                    FutureBuilder<List<String>>(
                      future: AdminImageLibrary.list(folder),
                      builder: (context, snapshot) => _grid(
                        context,
                        snapshot,
                        current,
                        empty: "No images available",
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
        ],
      ),
    ),
  );
}

Widget _grid(
  BuildContext context,
  AsyncSnapshot<List<String>> snapshot,
  String? current, {
  required String empty,
}) {
  if (snapshot.hasError) {
    return Center(child: Text(AppException.from(snapshot.error!).message));
  }
  final images = snapshot.data;
  if (images == null) {
    return const Center(child: CircularProgressIndicator());
  }
  if (images.isEmpty) {
    return Center(child: Text(empty, textAlign: TextAlign.center));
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
              borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
              border: Border.all(
                color: selected ? YAppColors.primary : YAppColors.grey,
                width: selected ? 2 : 1,
              ),
            ),
            child: Image(image: AppImage.provider(path), fit: BoxFit.contain),
          ),
        ),
      );
    },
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
