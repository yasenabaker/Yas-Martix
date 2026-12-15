import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';

/// One place that turns an image path into an [ImageProvider].
///
/// Catalogue images can be bundled assets (the sample catalogue) or
/// links uploaded from the admin panel. Links are cached on the device
/// (course video 45: CachedNetworkImage), so each image downloads once.
class AppImage {
  AppImage._();

  static bool isNetwork(String path) =>
      path.startsWith("https://") || path.startsWith("http://");

  static ImageProvider provider(String path) => isNetwork(path)
      ? CachedNetworkImageProvider(path)
      : AssetImage(path) as ImageProvider;
}
