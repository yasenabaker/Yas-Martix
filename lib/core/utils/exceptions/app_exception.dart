import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

/// The only error type that leaves a repository.
///
/// Repositories catch Firebase, platform and parsing errors and turn them
/// into an [AppException] with a message the user can read, so cubits and
/// screens never show a technical message (same idea as the course's
/// TFirebaseAuthException / TFirebaseException / TPlatformException, kept
/// in one place).
class AppException implements Exception {
  final String code;
  final String message;

  const AppException(this.message, {this.code = "unknown"});

  static const AppException noInternet = AppException(
    "No internet connection. Check your connection and try again.",
    code: "no-internet",
  );

  /// Maps any error to an [AppException].
  factory AppException.from(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseAuthException) {
      return AppException(_authMessage(error.code), code: error.code);
    }
    if (error is FirebaseException) {
      return AppException(_firebaseMessage(error.code), code: error.code);
    }
    if (error is PlatformException) {
      return AppException(_platformMessage(error.code), code: error.code);
    }
    if (error is FormatException) {
      return const AppException(
        "Some data has an invalid format. Please try again.",
        code: "format",
      );
    }
    return const AppException("Something went wrong. Please try again.");
  }

  static String _authMessage(String code) => switch (code) {
    "email-already-in-use" =>
      "This email is already registered. Sign in or use another email.",
    "invalid-email" => "The email address is not valid.",
    "weak-password" => "The password is too weak. Choose a stronger one.",
    "user-disabled" => "This account has been disabled. Contact support.",
    // Firebase returns one code for a wrong email or a wrong password on
    // purpose, so attackers cannot learn which emails have accounts.
    "invalid-credential" ||
    "wrong-password" ||
    "user-not-found" ||
    "INVALID_LOGIN_CREDENTIALS" => "Incorrect email or password.",
    "too-many-requests" =>
      "Too many attempts. Please wait a few minutes and try again.",
    "requires-recent-login" =>
      "For your security, please enter your password again.",
    "network-request-failed" =>
      "No internet connection. Check your connection and try again.",
    "operation-not-allowed" => "This sign-in method is not enabled.",
    "user-mismatch" => "These details belong to a different account.",
    "expired-action-code" || "invalid-action-code" =>
      "This link has expired or was already used. Request a new one.",
    _ => "Authentication failed. Please try again.",
  };

  static String _firebaseMessage(String code) => switch (code) {
    "permission-denied" => "You don't have permission to do this.",
    "unavailable" =>
      "The service is unavailable right now. Please try again shortly.",
    "not-found" => "The requested data was not found.",
    "resource-exhausted" =>
      "Too many requests right now. Please try again later.",
    "deadline-exceeded" => "The request took too long. Please try again.",
    _ => "Something went wrong. Please try again.",
  };

  static String _platformMessage(String code) => switch (code) {
    "network_error" =>
      "No internet connection. Check your connection and try again.",
    "sign_in_canceled" || "sign_in_cancelled" => "Sign in was cancelled.",
    _ => "Something went wrong on this device. Please try again.",
  };

  @override
  String toString() => "AppException($code): $message";
}
