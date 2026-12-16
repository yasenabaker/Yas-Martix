import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/data/repositories/order/order_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// Errors reach users as plain sentences, never as technical details, and
/// never tell an attacker which emails have accounts.
void main() {
  test("a wrong email and a wrong password read the same", () {
    final messages = {
      for (final code in [
        "wrong-password",
        "user-not-found",
        "invalid-credential",
        "INVALID_LOGIN_CREDENTIALS",
      ])
        AppException.from(FirebaseAuthException(code: code)).message,
    };
    expect(messages, {"Incorrect email or password."});
  });

  test("Firebase and platform errors become readable sentences", () {
    expect(
      AppException.from(
        FirebaseException(plugin: "cloud_firestore", code: "permission-denied"),
      ).message,
      "You don't have permission to do this.",
    );
    expect(
      AppException.from(
        FirebaseAuthException(code: "too-many-requests"),
      ).message,
      contains("Too many attempts"),
    );
    expect(
      AppException.from(PlatformException(code: "network_error")).code,
      "network_error",
    );
    expect(AppException.from(const FormatException("x")).code, "format");
  });

  test("an unknown error never shows its raw text", () {
    final e = AppException.from(
      StateError("secret stack trace with /home/user/path"),
    );
    expect(e.message, "Something went wrong. Please try again.");
    expect(e.message.contains("secret"), isFalse);
  });

  test("an order refused by the rules explains why", () {
    expect(FirestoreOrderRepository.refused.message, contains("promo code"));
  });
}
