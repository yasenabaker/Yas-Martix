import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/images/app_picture.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/media/cubit/media_cubit.dart';
import 'package:yas_martix/admin/features/media/presentation/widgets/media_grid.dart';
import 'package:yas_martix/admin/features/media/presentation/widgets/media_uploader.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/media_model.dart';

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

/// One picture (thumbnail, logo, banner...); null when closed.
Future<String?> pickImage(
  BuildContext context, {
  required String folder,
  required String title,
  String? current,
}) async {
  final picked = await pickImages(
    context,
    folder: folder,
    title: title,
    selected: [if (current != null && current.isNotEmpty) current],
    multiple: false,
  );
  return picked == null || picked.isEmpty ? null : picked.first;
}

/// The course's media bottom sheet (video 96): upload into the folder,
/// browse it 20 at a time, tick one or several pictures, "Add". What the
/// Media library already read is reused, so it costs no new reads. A
/// second tab lists the pictures bundled with the app.
Future<List<String>?> pickImages(
  BuildContext context, {
  required String folder,
  required String title,
  List<String> selected = const [],
  bool multiple = true,
}) {
  final cubit = context.read<MediaCubit>();
  final mediaFolder = AdminImageLibrary.mediaFolderOf(folder);
  if (cubit.state.folder != mediaFolder) cubit.showFolder(mediaFolder);
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    // The whole screen, as in the course (video 96).
    constraints: const BoxConstraints(),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: _MediaSheet(
        title: title,
        assetFolder: folder,
        mediaFolder: mediaFolder,
        initial: selected,
        multiple: multiple,
      ),
    ),
  );
}

class _MediaSheet extends StatefulWidget {
  final String title;
  final String assetFolder;
  final MediaFolder mediaFolder;
  final List<String> initial;
  final bool multiple;

  const _MediaSheet({
    required this.title,
    required this.assetFolder,
    required this.mediaFolder,
    required this.initial,
    required this.multiple,
  });

  @override
  State<_MediaSheet> createState() => _MediaSheetState();
}

class _MediaSheetState extends State<_MediaSheet> {
  late final List<String> _selected = [...widget.initial];
  late bool _library = context.read<MediaCubit>().canUpload;
  late final Future<List<String>> _assets = AdminImageLibrary.list(
    widget.assetFolder,
  );

  void _toggle(String url) => setState(() {
    if (_selected.contains(url)) {
      _selected.remove(url);
    } else if (widget.multiple) {
      _selected.add(url);
    } else {
      _selected
        ..clear()
        ..add(url);
    }
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final actions = [
      OutlinedButton.icon(
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Iconsax.close_circle),
        label: const Text("Close"),
      ),
      const SizedBox(width: YSizes.sm),
      ElevatedButton.icon(
        onPressed: () =>
            Navigator.of(context).pop(_selected.isEmpty ? null : _selected),
        icon: const Icon(Iconsax.add),
        label: Text(widget.multiple ? "Add (${_selected.length})" : "Add"),
      ),
    ];
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 1,
      minChildSize: 0.5,
      maxChildSize: 1,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(YSizes.lg, 0, YSizes.lg, YSizes.lg),
        children: [
          Text(widget.title, style: textTheme.titleLarge),
          const SizedBox(height: YSizes.spaceBtwItems),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text("Media library")),
              ButtonSegment(value: false, label: Text("App images")),
            ],
            selected: {_library},
            onSelectionChanged: (s) => setState(() => _library = s.first),
          ),
          const SizedBox(height: YSizes.spaceBtwItems),
          if (_library) ...[
            if (context.read<MediaCubit>().canUpload)
              MediaUploader(
                initialFolder: widget.mediaFolder,
                onUploaded: (added) {
                  for (final m in added) {
                    _toggle(m.url);
                  }
                },
              ),
            const SizedBox(height: YSizes.spaceBtwItems),
            AdminCard(
              padding: const EdgeInsets.all(YSizes.md),
              child: MediaGrid(
                selected: _selected.toSet(),
                onToggle: (m) => _toggle(m.url),
                actions: actions,
              ),
            ),
          ] else
            AdminCard(
              padding: const EdgeInsets.all(YSizes.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: actions),
                  const SizedBox(height: YSizes.spaceBtwItems),
                  FutureBuilder<List<String>>(
                    future: _assets,
                    builder: (context, snapshot) {
                      final images = snapshot.data;
                      if (images == null) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return Wrap(
                        spacing: YSizes.spaceBtwItems,
                        runSpacing: YSizes.spaceBtwItems,
                        children: [
                          for (final path in images)
                            _AssetTile(
                              path: path,
                              isSelected: _selected.contains(path),
                              onTap: () => _toggle(path),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AssetTile extends StatelessWidget {
  final String path;
  final bool isSelected;
  final VoidCallback onTap;

  const _AssetTile({
    required this.path,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: path.split("/").last,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
        child: Container(
          width: 96,
          height: 96,
          padding: const EdgeInsets.all(YSizes.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
            border: Border.all(
              color: isSelected ? YAppColors.primary : YAppColors.grey,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: AppPicture(path, fit: BoxFit.contain),
        ),
      ),
    );
  }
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
                  : AppPicture(value, fit: BoxFit.contain),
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
