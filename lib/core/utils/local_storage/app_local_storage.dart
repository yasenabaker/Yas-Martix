import 'package:shared_preferences/shared_preferences.dart';

/// Small device settings only. Never passwords, tokens or personal data.
///
/// Per-user data (cart, wishlist) uses [userKey], so two accounts on the
/// same phone never see each other's items.
class AppLocalStorage {
  static const String _onboardingSeen = "onboarding_seen";
  static const String _rememberedEmail = "remembered_email";

  final SharedPreferencesAsync _prefs;

  AppLocalStorage({SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  Future<bool> isOnboardingSeen() async =>
      await _prefs.getBool(_onboardingSeen) ?? false;

  Future<void> setOnboardingSeen() => _prefs.setBool(_onboardingSeen, true);

  /// "Remember Me" keeps the email only. The course also stored the
  /// password in plain text; Firebase already keeps the session, so the
  /// password is never saved on the device.
  Future<String?> rememberedEmail() => _prefs.getString(_rememberedEmail);

  Future<void> setRememberedEmail(String? email) => email == null
      ? _prefs.remove(_rememberedEmail)
      : _prefs.setString(_rememberedEmail, email);

  static String userKey(String uid, String name) => "user_${uid}_$name";

  Future<String?> readUserValue(String uid, String name) =>
      _prefs.getString(userKey(uid, name));

  Future<void> writeUserValue(String uid, String name, String value) =>
      _prefs.setString(userKey(uid, name), value);
}
