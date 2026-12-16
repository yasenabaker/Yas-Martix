import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/media/cubit/media_cubit.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/media_model.dart';

/// The course's upload area (video 93): drop pictures or "Select Images",
/// choose the folder, check the thumbnails, then "Upload". An "Uploading
/// Images" dialog shows while they are sent.
class MediaUploader extends StatefulWidget {
  /// Folder chosen at first (e.g. the picker's folder).
  final MediaFolder? initialFolder;

  /// Called with what was uploaded.
  final ValueChanged<List<MediaModel>>? onUploaded;

  const MediaUploader({super.key, this.initialFolder, this.onUploaded});

  @override
  State<MediaUploader> createState() => _MediaUploaderState();
}

class _MediaUploaderState extends State<MediaUploader> {
  DropzoneViewController? _dropzone;
  bool _hovering = false;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<MediaCubit>();
    if (widget.initialFolder != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => cubit.setUploadFolder(widget.initialFolder),
      );
    }
  }

  Future<void> _select() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    final picked = <PickedImage>[
      for (final f in files) (name: f.name, bytes: await f.readAsBytes()),
    ];
    if (mounted) context.read<MediaCubit>().addPending(picked);
  }

  Future<void> _dropped(List<DropzoneFileInterface>? files) async {
    final controller = _dropzone;
    if (files == null || controller == null) return;
    final picked = <PickedImage>[
      for (final f in files)
        (
          name: await controller.getFilename(f),
          bytes: await controller.getFileData(f),
        ),
    ];
    if (mounted) {
      setState(() => _hovering = false);
      context.read<MediaCubit>().addPending(picked);
    }
  }

  Future<void> _upload() async {
    final cubit = context.read<MediaCubit>();
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _UploadingDialog(),
    );
    final added = await cubit.upload();
    navigator.pop();
    if (added.isNotEmpty) widget.onUploaded?.call(added);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return BlocBuilder<MediaCubit, MediaState>(
      builder: (context, state) {
        final cubit = context.read<MediaCubit>();
        final drop = Container(
          height: 220,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
            border: Border.all(
              color: _hovering ? YAppColors.primary : YAppColors.grey,
              width: _hovering ? 2 : 1,
            ),
          ),
          child: Stack(
            children: [
              if (kIsWeb)
                DropzoneView(
                  mime: const ["image/jpeg", "image/png", "image/webp"],
                  operation: DragOperation.copy,
                  onCreated: (c) => _dropzone = c,
                  onHover: () => setState(() => _hovering = true),
                  onLeave: () => setState(() => _hovering = false),
                  onDropFiles: _dropped,
                ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Iconsax.gallery_import, size: 48),
                    const SizedBox(height: YSizes.sm),
                    Text(
                      kIsWeb ? "Drag and Drop Images here" : "Add images",
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: YSizes.spaceBtwItems),
                    OutlinedButton(
                      onPressed: state.isUploading ? null : _select,
                      child: const Text("Select Images"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminCard(padding: const EdgeInsets.all(YSizes.md), child: drop),
            if (state.pending.isNotEmpty) ...[
              const SizedBox(height: YSizes.spaceBtwItems),
              AdminCard(
                padding: const EdgeInsets.all(YSizes.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: YSizes.spaceBtwItems,
                      runSpacing: YSizes.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("Select Folder", style: textTheme.titleSmall),
                            const SizedBox(width: YSizes.sm),
                            SizedBox(
                              width: 180,
                              child: DropdownButtonFormField<MediaFolder>(
                                initialValue: state.uploadFolder,
                                isDense: true,
                                hint: const Text("Folder"),
                                icon: const Icon(Iconsax.arrow_down_1),
                                items: [
                                  for (final f in MediaFolder.values)
                                    DropdownMenuItem(
                                      value: f,
                                      child: Text(f.label),
                                    ),
                                ],
                                onChanged: cubit.setUploadFolder,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: state.isUploading
                                  ? null
                                  : cubit.clearPending,
                              child: const Text("Remove All"),
                            ),
                            const SizedBox(width: YSizes.sm),
                            SizedBox(
                              width: 140,
                              child: ElevatedButton(
                                onPressed: state.isUploading ? null : _upload,
                                child: Text("Upload (${state.pending.length})"),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: YSizes.spaceBtwItems),
                    Wrap(
                      spacing: YSizes.sm,
                      runSpacing: YSizes.sm,
                      children: [
                        for (var i = 0; i < state.pending.length; i++)
                          _PendingTile(
                            file: state.pending[i],
                            onRemove: () => cubit.removePending(i),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _PendingTile extends StatelessWidget {
  final PickedImage file;
  final VoidCallback onRemove;

  const _PendingTile({required this.file, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 80,
          height: 80,
          padding: const EdgeInsets.all(YSizes.xs),
          decoration: BoxDecoration(
            color: YAppColors.light,
            borderRadius: BorderRadius.circular(YSizes.borderRadiusMd),
          ),
          // A damaged file shows an icon instead of breaking the list.
          child: Image.memory(
            file.bytes,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) =>
                const Icon(Iconsax.gallery_slash, color: YAppColors.darkGrey),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: IconButton(
            tooltip: "Remove ${file.name}",
            visualDensity: VisualDensity.compact,
            iconSize: 16,
            onPressed: onRemove,
            icon: const Icon(Iconsax.close_circle, color: YAppColors.error),
          ),
        ),
      ],
    );
  }
}

class _UploadingDialog extends StatelessWidget {
  const _UploadingDialog();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      backgroundColor: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      title: const Text("Uploading Images"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Iconsax.cloud_plus, size: 96, color: YAppColors.primary),
          const SizedBox(height: YSizes.spaceBtwItems),
          const LinearProgressIndicator(),
          const SizedBox(height: YSizes.spaceBtwItems),
          Text(
            "Sit tight. Your images are uploading...",
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
