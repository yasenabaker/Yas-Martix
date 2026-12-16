/// Cloudinary (free plan) keeps the uploaded pictures; Firebase Storage
/// needs the paid plan.
///
/// The cloud name and the unsigned preset are public by design (any web
/// page that uploads shows them), so they have defaults here. Another
/// account can override them at build time:
///
///   --dart-define=CLOUDINARY_CLOUD_NAME=... \
///   --dart-define=CLOUDINARY_UPLOAD_PRESET=...
///
/// The preset `yas_martix_admin` is Unsigned, accepts jpg/png/webp only
/// and refuses a chosen public ID, so nobody can overwrite a picture
/// (docs/ISSUES_LOG.md, APP-35). The API secret is never put in the app.
class CloudinaryConfig {
  CloudinaryConfig._();

  static const String cloudName = String.fromEnvironment(
    "CLOUDINARY_CLOUD_NAME",
    defaultValue: "inazwvpv",
  );
  static const String uploadPreset = String.fromEnvironment(
    "CLOUDINARY_UPLOAD_PRESET",
    defaultValue: "yas_martix_admin",
  );

  static bool get isConfigured =>
      cloudName.isNotEmpty && uploadPreset.isNotEmpty;

  static const int maxBytes = 5 * 1024 * 1024;
  static const List<String> allowedExtensions = ["jpg", "jpeg", "png", "webp"];
}
