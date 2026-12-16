import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/list/admin_list_table.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/media/cubit/media_cubit.dart';
import 'package:yas_martix/admin/features/media/presentation/widgets/media_grid.dart';
import 'package:yas_martix/admin/features/media/presentation/widgets/media_uploader.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// The Media library (course videos 92-96): "Upload Images" opens the
/// upload area; a folder is read 20 pictures at a time; a picture opens
/// with its name, link (Copy URL) and Delete.
class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});

  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  bool _showUploader = false;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MediaCubit>();
    return AdminLayout(
      route: AdminRoutes.media,
      actions: [
        if (cubit.canUpload)
          SizedBox(
            width: 200,
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _showUploader = !_showUploader),
              icon: Icon(
                _showUploader ? Iconsax.close_circle : Iconsax.cloud_plus,
              ),
              label: Text(_showUploader ? "Close Upload" : "Upload Images"),
            ),
          ),
      ],
      child: BlocListener<MediaCubit, MediaState>(
        listenWhen: (a, b) =>
            b.errorMessage.isNotEmpty || b.doneMessage.isNotEmpty,
        listener: (context, state) {
          if (state.errorMessage.isNotEmpty) {
            YLoaders.error(context, "Oh snap!", message: state.errorMessage);
          } else {
            YLoaders.success(context, state.doneMessage);
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!cubit.canUpload) ...[
              const _SetupCard(),
              const SizedBox(height: YSizes.spaceBtwSections),
            ],
            if (_showUploader) ...[
              const MediaUploader(),
              const SizedBox(height: YSizes.spaceBtwSections),
            ],
            AdminCard(
              padding: const EdgeInsets.all(YSizes.lg),
              child: MediaGrid(onOpen: (item) => _details(context, item)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _details(BuildContext context, MediaModel item) async {
    final cubit = context.read<MediaCubit>();
    await showDialog<void>(
      context: context,
      builder: (dialog) {
        final textTheme = Theme.of(dialog).textTheme;
        Widget row(String label, Widget value) => Padding(
          padding: const EdgeInsets.only(bottom: YSizes.sm),
          child: Row(
            children: [
              SizedBox(
                width: 110,
                child: Text(label, style: textTheme.labelLarge),
              ),
              Expanded(child: value),
            ],
          ),
        );
        return Dialog(
          backgroundColor: Theme.of(dialog).colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(YSizes.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      tooltip: "Close",
                      onPressed: () => Navigator.of(dialog).pop(),
                      icon: const Icon(Iconsax.close_circle),
                    ),
                  ),
                  Container(
                    height: 280,
                    padding: const EdgeInsets.all(YSizes.md),
                    decoration: BoxDecoration(
                      color: YAppColors.light,
                      borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                    ),
                    child: Image(image: AppImage.provider(item.url)),
                  ),
                  const Divider(height: YSizes.spaceBtwSections),
                  row(
                    "Image Name:",
                    Text(item.name, overflow: TextOverflow.ellipsis),
                  ),
                  row(
                    "Image URL:",
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.url,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: YSizes.sm),
                        OutlinedButton(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: item.url),
                            );
                            if (dialog.mounted) {
                              YLoaders.success(dialog, "URL copied");
                            }
                          },
                          child: const Text("Copy URL"),
                        ),
                      ],
                    ),
                  ),
                  row(
                    "Details:",
                    Text(
                      [
                        item.folder.label,
                        if (item.width > 0) "${item.width}×${item.height}",
                        item.sizeLabel,
                      ].join(" · "),
                    ),
                  ),
                  const SizedBox(height: YSizes.sm),
                  Center(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: YAppColors.error,
                      ),
                      onPressed: () async {
                        final ok = await confirmDelete(
                          dialog,
                          'The picture "${item.name}"',
                        );
                        if (!ok || !dialog.mounted) return;
                        Navigator.of(dialog).pop();
                        await cubit.remove(item);
                      },
                      child: const Text("Delete Image"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shown when the build has no Cloudinary values (see CloudinaryConfig).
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
                  "Pictures are stored on Cloudinary (free). This build has no "
                  "cloud name or upload preset (see CloudinaryConfig). Until "
                  "then the forms use the pictures bundled with the app.",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
