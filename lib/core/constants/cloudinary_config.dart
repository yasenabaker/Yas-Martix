/// Cloudinary (free plan) keeps the uploaded pictures; Firebase Storage
/// needs the paid plan. Both values come from the build, not the code:
///
///   flutter run -d chrome -t lib/main_admin.dart \
///     --dart-define=CLOUDINARY_CLOUD_NAME=your-cloud \
///     --dart-define=CLOUDINARY_UPLOAD_PRESET=yas_martix_admin
///
/// The preset must be "Unsigned" and limited in Cloudinary to images,
/// 5 MB and the `yas-martix` folder (docs/ISSUES_LOG.md, APP-35). The API
/// secret is never put in the app.
class CloudinaryConfig {
  CloudinaryConfig._();

  static const String cloudName = String.fromEnvironment(
    "CLOUDINARY_CLOUD_NAME",
  );
  static const String uploadPreset = String.fromEnvironment(
    "CLOUDINARY_UPLOAD_PRESET",
  );

  static bool get isConfigured =>
      cloudName.isNotEmpty && uploadPreset.isNotEmpty;

  static const int maxBytes = 5 * 1024 * 1024;
  static const List<String> allowedExtensions = ["jpg", "jpeg", "png", "webp"];
}
