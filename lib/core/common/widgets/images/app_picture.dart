import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/loaders/shimmer_effect.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// A catalogue picture (asset or uploaded link). While it loads, the
/// course's shimmer fills its place; then the picture fades in. A broken
/// link shows a quiet picture icon (ISSUES_LOG UI-02).
class AppPicture extends StatelessWidget {
  final String path;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final String? semanticLabel;

  /// Tints the picture (e.g. a white icon in dark mode).
  final Color? color;

  const AppPicture(
    this.path, {
    super.key,
    this.fit = BoxFit.contain,
    this.width,
    this.height,
    this.semanticLabel,
    this.color,
  });

  static const fadeDuration = Duration(milliseconds: 250);

  /// Starts loading [paths] now, so the pictures are ready when the rows
  /// that show them are built.
  static void preload(BuildContext context, Iterable<String> paths) {
    for (final path in paths.where((p) => p.isNotEmpty).take(60)) {
      precacheImage(AppImage.provider(path), context, onError: (_, _) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) return _placeholder();
    return Image(
      image: AppImage.provider(path),
      fit: fit,
      color: color,
      width: width,
      height: height,
      semanticLabel: semanticLabel,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, sync) => sync
          ? child
          : Stack(
              fit: StackFit.passthrough,
              alignment: Alignment.center,
              children: [
                if (frame == null)
                  const Positioned.fill(child: YShimmerEffect(radius: 8)),
                AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: fadeDuration,
                  curve: Curves.easeOut,
                  child: child,
                ),
              ],
            ),
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  Widget _placeholder() => SizedBox(
    width: width,
    height: height,
    child: const Center(child: Icon(Iconsax.image, color: YAppColors.darkGrey)),
  );
}
