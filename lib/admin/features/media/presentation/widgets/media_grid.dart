import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/images/app_picture.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/features/media/cubit/media_cubit.dart';
import 'package:yas_martix/core/common/widgets/loaders/shimmer_effect.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/media_model.dart';

/// "Media Folders" dropdown, the pictures of that folder (20 at a time,
/// "Load More"), as in course video 94. Either opens a picture
/// ([onOpen]) or lets pictures be ticked ([selected] / [onToggle]).
class MediaGrid extends StatelessWidget {
  final ValueChanged<MediaModel>? onOpen;
  final Set<String> selected;
  final ValueChanged<MediaModel>? onToggle;

  /// Shown at the end of the header row (e.g. Close / Add).
  final List<Widget> actions;

  const MediaGrid({
    super.key,
    this.onOpen,
    this.selected = const {},
    this.onToggle,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return BlocBuilder<MediaCubit, MediaState>(
      builder: (context, state) {
        final cubit = context.read<MediaCubit>();
        final folder = state.folder;
        final page = folder == null ? null : state.pageOf(folder);
        return Column(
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
                    Flexible(
                      child: Text(
                        "Media Folders",
                        style: textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: YSizes.sm),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 180),
                        child: DropdownButtonFormField<MediaFolder>(
                          key: ValueKey(folder),
                          initialValue: folder,
                          isDense: true,
                          isExpanded: true,
                          hint: const Text("Folders"),
                          icon: const Icon(Iconsax.arrow_down_1),
                          items: [
                            for (final f in MediaFolder.values)
                              DropdownMenuItem(value: f, child: Text(f.label)),
                          ],
                          onChanged: cubit.showFolder,
                        ),
                      ),
                    ),
                  ],
                ),
                if (actions.isNotEmpty)
                  Row(mainAxisSize: MainAxisSize.min, children: actions),
              ],
            ),
            const SizedBox(height: YSizes.spaceBtwSections),
            if (page == null)
              const _Empty("Select a folder to see its pictures")
            else if (page.items.isEmpty && page.isLoading)
              // The course's shimmer tiles while the folder is read.
              const _ShimmerTiles(count: 12)
            else if (page.items.isEmpty)
              const _Empty("No pictures in this folder yet")
            else ...[
              Wrap(
                spacing: YSizes.spaceBtwItems,
                runSpacing: YSizes.spaceBtwItems,
                children: [
                  for (final item in page.items)
                    _Tile(
                      item: item,
                      isSelected: selected.contains(item.url),
                      selectable: onToggle != null,
                      onTap: () => onToggle != null
                          ? onToggle!(item)
                          : onOpen?.call(item),
                    ),
                ],
              ),
              if (page.isLoading) ...[
                const SizedBox(height: YSizes.spaceBtwItems),
                const _ShimmerTiles(count: 6),
              ],
              if (page.hasMore) ...[
                const SizedBox(height: YSizes.spaceBtwSections),
                Center(
                  child: SizedBox(
                    width: 160,
                    child: ElevatedButton.icon(
                      onPressed: page.isLoading
                          ? null
                          : () => cubit.loadMore(folder!),
                      icon: page.isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Iconsax.arrow_down),
                      label: const Text("Load More"),
                    ),
                  ),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _ShimmerTiles extends StatelessWidget {
  final int count;
  const _ShimmerTiles({required this.count});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: YSizes.spaceBtwItems,
    runSpacing: YSizes.spaceBtwItems,
    children: [
      for (var i = 0; i < count; i++)
        const Column(
          children: [
            YShimmerEffect(width: 96, height: 96),
            SizedBox(height: YSizes.xs),
            YShimmerEffect(width: 72, height: 12, radius: 4),
          ],
        ),
    ],
  );
}

class _Empty extends StatelessWidget {
  final String text;
  const _Empty(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(YSizes.lg),
    child: Center(child: Text(text, textAlign: TextAlign.center)),
  );
}

class _Tile extends StatelessWidget {
  final MediaModel item;
  final bool isSelected;
  final bool selectable;
  final VoidCallback onTap;

  const _Tile({
    required this.item,
    required this.isSelected,
    required this.selectable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: 96,
      child: Column(
        children: [
          Semantics(
            button: true,
            selected: isSelected,
            label: item.name,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
              child: Stack(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    padding: const EdgeInsets.all(YSizes.sm),
                    decoration: BoxDecoration(
                      color: YAppColors.light,
                      borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                      border: Border.all(
                        color: isSelected
                            ? YAppColors.primary
                            : YAppColors.grey,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: AppPicture(item.url, fit: BoxFit.contain),
                  ),
                  if (selectable)
                    Positioned(
                      right: 2,
                      top: 2,
                      child: Icon(
                        isSelected ? Iconsax.tick_square5 : Iconsax.stop,
                        size: 20,
                        color: isSelected
                            ? YAppColors.primary
                            : YAppColors.darkGrey,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: YSizes.xs),
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}
