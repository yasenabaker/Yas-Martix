import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/layout/admin_breakpoints.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/media/cubit/media_cubit.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// The Media library (course videos 92-96): upload pictures to Cloudinary
/// into a folder, browse them, copy a link or remove one. Every image
/// field in the panel can then pick from here.
class MediaScreen extends StatelessWidget {
  const MediaScreen({super.key});

  /// Opens the browser's file dialog; returns the chosen pictures.
  static Future<List<PickedImage>> pickFiles() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    return [
      for (final f in files) (name: f.name, bytes: await f.readAsBytes()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      route: AdminRoutes.media,
      child: BlocConsumer<MediaCubit, MediaState>(
        listener: (context, state) {
          if (state.errorMessage.isNotEmpty) {
            YLoaders.error(context, "Oh snap!", message: state.errorMessage);
          } else if (state.doneMessage.isNotEmpty) {
            YLoaders.success(context, state.doneMessage);
          }
        },
        builder: (context, state) {
          final cubit = context.read<MediaCubit>();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!cubit.canUpload) ...[
                const _SetupCard(),
                const SizedBox(height: YSizes.spaceBtwSections),
              ] else ...[
                _UploadCard(state: state),
                const SizedBox(height: YSizes.spaceBtwSections),
              ],
              AdminCard(
                padding: const EdgeInsets.all(YSizes.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: YSizes.sm,
                      runSpacing: YSizes.sm,
                      children: [
                        ChoiceChip(
                          label: Text("All (${state.items.length})"),
                          selected: state.folder == null,
                          onSelected: (_) => cubit.showFolder(null),
                        ),
                        for (final f in MediaFolder.values)
                          ChoiceChip(
                            label: Text("${f.label} (${state.countOf(f)})"),
                            selected: state.folder == f,
                            onSelected: (_) => cubit.showFolder(f),
                          ),
                      ],
                    ),
                    const SizedBox(height: YSizes.spaceBtwSections),
                    if (state.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(YSizes.lg),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (state.visible.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(YSizes.lg),
                        child: Center(child: Text("No pictures here yet")),
                      )
                    else
                      Wrap(
                        spacing: YSizes.spaceBtwItems,
                        runSpacing: YSizes.spaceBtwItems,
                        children: [
                          for (final item in state.visible)
                            _Tile(
                              item: item,
                              onTap: () => _details(context, item),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static final _date = DateFormat("dd MMM yyyy, HH:mm");

  Future<void> _details(BuildContext context, MediaModel item) async {
    final cubit = context.read<MediaCubit>();
    await showDialog<void>(
      context: context,
      builder: (dialog) {
        final textTheme = Theme.of(dialog).textTheme;
        return AlertDialog(
          title: Text(item.name, overflow: TextOverflow.ellipsis),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: Center(
                    child: Image(image: AppImage.provider(item.url)),
                  ),
                ),
                const SizedBox(height: YSizes.spaceBtwItems),
                Text(
                  "${item.folder.label} · ${item.width}×${item.height} · ${item.sizeLabel}",
                  style: textTheme.bodyMedium,
                ),
                if (item.createdAt != null)
                  Text(
                    "Uploaded ${_date.format(item.createdAt!)}",
                    style: textTheme.bodySmall,
                  ),
                const SizedBox(height: YSizes.sm),
                SelectableText(item.url, style: textTheme.bodySmall),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: item.url));
                if (dialog.mounted) {
                  YLoaders.success(dialog, "Link copied");
                }
              },
              icon: const Icon(Iconsax.copy),
              label: const Text("Copy link"),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: YAppColors.error),
              onPressed: () {
                Navigator.of(dialog).pop();
                cubit.remove(item);
              },
              icon: const Icon(Iconsax.trash),
              label: const Text("Remove"),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }
}

class _UploadCard extends StatefulWidget {
  final MediaState state;
  const _UploadCard({required this.state});

  @override
  State<_UploadCard> createState() => _UploadCardState();
}

class _UploadCardState extends State<_UploadCard> {
  MediaFolder _folder = MediaFolder.products;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MediaCubit>();
    final busy = widget.state.uploading > 0;
    final mobile = AdminBreakpoints.isMobile(context);
    final folder = DropdownButtonFormField<MediaFolder>(
      initialValue: _folder,
      icon: const Icon(Iconsax.arrow_down_1),
      decoration: const InputDecoration(
        labelText: "Folder",
        prefixIcon: Icon(Iconsax.folder),
      ),
      items: [
        for (final f in MediaFolder.values)
          DropdownMenuItem(value: f, child: Text(f.label)),
      ],
      onChanged: (f) => setState(() => _folder = f ?? _folder),
    );
    final button = AppButton(
      text: busy ? "Uploading ${widget.state.uploading}..." : "Upload pictures",
      isLoading: busy,
      onPressed: () async {
        final files = await MediaScreen.pickFiles();
        await cubit.upload(files, _folder);
      },
    );
    return AdminCard(
      padding: const EdgeInsets.all(YSizes.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Upload", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: YSizes.xs),
          Text(
            "JPG, PNG or WebP, up to 5 MB each. Several at once is fine.",
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: YSizes.spaceBtwItems),
          if (mobile) ...[
            folder,
            const SizedBox(height: YSizes.spaceBtwItems),
            button,
          ] else
            Row(
              children: [
                SizedBox(width: 280, child: folder),
                const SizedBox(width: YSizes.spaceBtwItems),
                SizedBox(width: 240, child: button),
              ],
            ),
        ],
      ),
    );
  }
}

/// Shown until the Cloudinary values are given to the build.
class _SetupCard extends StatelessWidget {
  const _SetupCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AdminCard(
      padding: const EdgeInsets.all(YSizes.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Iconsax.cloud_connection, color: YAppColors.warning),
          const SizedBox(width: YSizes.spaceBtwItems),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Uploads are not set up yet",
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: YSizes.xs),
                const Text(
                  "Pictures are stored on Cloudinary (free). Create an unsigned "
                  "upload preset there, then start the panel with "
                  "--dart-define=CLOUDINARY_CLOUD_NAME=... and "
                  "--dart-define=CLOUDINARY_UPLOAD_PRESET=... . Until then the "
                  "forms use the pictures bundled with the app.",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final MediaModel item;
  final VoidCallback onTap;

  const _Tile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: item.name,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
        child: Container(
          width: 140,
          height: 140,
          padding: const EdgeInsets.all(YSizes.sm),
          decoration: BoxDecoration(
            color: YAppColors.light,
            borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
            border: Border.all(color: YAppColors.grey),
          ),
          child: Image(image: AppImage.provider(item.url), fit: BoxFit.contain),
        ),
      ),
    );
  }
}
