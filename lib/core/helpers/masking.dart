/// Hides personal data on screen until someone asks to see it
/// (shoulder-surfing, screen sharing, screenshots).
enum SensitiveKind { email, phone, street }

abstract final class Masking {
  static const dot = "•";

  static String mask(String value, SensitiveKind kind) => switch (kind) {
    SensitiveKind.email => email(value),
    SensitiveKind.phone => phone(value),
    SensitiveKind.street => street(value),
  };

  /// "yassin@yasmartix.com" -> "ya••••@•••.com"
  static String email(String value) {
    final at = value.indexOf("@");
    if (at < 1) return value.isEmpty ? "" : dot * 6;
    final local = value.substring(0, at);
    final domain = value.substring(at + 1);
    final dotIndex = domain.lastIndexOf(".");
    final ending = dotIndex < 0 ? "" : domain.substring(dotIndex);
    final start = local.length > 2 ? local.substring(0, 2) : local[0];
    return "$start${dot * 4}@${dot * 3}$ending";
  }

  /// "01012345678" -> "••••••••678"; only the last 3 digits stay.
  static String phone(String value) {
    final digits = value.replaceAll(RegExp(r"\D"), "");
    if (digits.isEmpty) return "";
    if (digits.length <= 3) return dot * digits.length;
    return "${dot * (digits.length - 3)}${digits.substring(digits.length - 3)}";
  }

  /// The house and street go; the city and country stay readable.
  static String street(String value) => value.trim().isEmpty ? "" : dot * 8;
}
