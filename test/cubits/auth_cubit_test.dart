import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';

import '../helpers/fake_backend.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeUserRepository users;
  late FakeNetworkInfo network;
  late AppLocalStorage storage;
  late AuthCubit cubit;

  setUp(() async {
    auth = FakeAuthRepository();
    users = FakeUserRepository();
    network = FakeNetworkInfo();
    storage = AppLocalStorage();
    await storage.setRememberedEmail(null);
    cubit = AuthCubit(
      authRepository: auth,
      userRepository: users,
      networkInfo: network,
      localStorage: storage,
    );
  });

  tearDown(() => cubit.close());

  Future<void> signUpNewUser({String email = "new@mail.com"}) => cubit.signUp(
    firstName: " Sara ",
    lastName: "Ali",
    userName: "sara",
    email: email,
    phoneNumber: "01011112222",
    password: "Strong#123",
  );

  group("sign up", () {
    test("creates the login, saves the profile and sends a verification "
        "email, but does not log in yet", () async {
      await signUpNewUser();

      expect(cubit.state.status, AuthStatus.signedUp);
      expect(cubit.state.isLoggedIn, isFalse);
      final saved = users.users[cubit.state.user!.id]!;
      expect(saved.firstName, "Sara", reason: "input is trimmed");
      expect(saved.email, "new@mail.com");
      expect(auth.verificationEmailsSent, 1);
    });

    test("an email already in use shows a readable message", () async {
      await signUpNewUser(email: demoEmail);

      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.message, contains("already registered"));
    });

    test("if the profile cannot be saved, the new login is removed", () async {
      users.failOnSave = true;
      await signUpNewUser();

      expect(cubit.state.status, AuthStatus.failure);
      expect(auth.calls, containsAllInOrder(["signUp", "deleteAccount"]));
      expect(auth.currentUser, isNull);
    });

    test("nothing is sent without internet", () async {
      network.connected = false;
      await signUpNewUser();

      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.message, AppException.noInternet.message);
      expect(auth.calls, isEmpty);
    });
  });

  group("login", () {
    test("a verified user logs in with the Firestore profile", () async {
      await cubit.login(email: demoEmail, password: demoPassword);

      expect(cubit.state.status, AuthStatus.signedIn);
      expect(cubit.state.isLoggedIn, isTrue);
      expect(cubit.state.user!.fullName, "Yassin Abaker");
    });

    test("a wrong password never says which part was wrong", () async {
      await cubit.login(email: demoEmail, password: "wrong");

      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.message, "Incorrect email or password.");
      expect(cubit.state.isLoggedIn, isFalse);
    });

    test("an unverified user is sent to verify the email", () async {
      await signUpNewUser();
      await cubit.logout();
      await cubit.login(email: "new@mail.com", password: "Strong#123");

      expect(cubit.state.status, AuthStatus.needsVerification);
      expect(cubit.state.isLoggedIn, isFalse);
      expect(auth.verificationEmailsSent, 2);
    });

    test(
      "Remember Me stores the email only, and unticking forgets it",
      () async {
        await cubit.login(
          email: demoEmail,
          password: demoPassword,
          rememberMe: true,
        );
        expect(await cubit.rememberedEmail(), demoEmail);

        await cubit.login(email: demoEmail, password: demoPassword);
        expect(await cubit.rememberedEmail(), isNull);
      },
    );

    test("an account without a profile document gets one", () async {
      users.users.clear();
      await cubit.login(email: demoEmail, password: demoPassword);

      expect(cubit.state.isLoggedIn, isTrue);
      expect(users.users[demoUser.id]!.email, demoEmail);
      expect(users.users[demoUser.id]!.userName, "yassin");
    });
  });

  group("email verification", () {
    test("the check succeeds only after the link is clicked", () async {
      await signUpNewUser();

      expect(await cubit.checkEmailVerified(), isFalse);
      expect(cubit.state.status, AuthStatus.signedUp, reason: "quiet check");

      auth.verifyEmail("new@mail.com");
      expect(await cubit.checkEmailVerified(), isTrue);
      expect(cubit.state.status, AuthStatus.verified);

      cubit.completeSignUp();
      expect(cubit.state.isLoggedIn, isTrue);
    });

    test("Continue before clicking the link explains why", () async {
      await signUpNewUser();
      await cubit.checkEmailVerified(showErrors: true);

      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.message, contains("not verified"));
    });
  });

  test("forgot password sends the reset email", () async {
    await cubit.sendPasswordResetEmail(" $demoEmail ");

    expect(cubit.state.status, AuthStatus.resetEmailSent);
    expect(auth.resetEmailsSent, [demoEmail]);
  });

  group("session", () {
    test("restoreSession logs a returning verified user back in", () async {
      await auth.signIn(email: demoEmail, password: demoPassword);
      await cubit.restoreSession();

      expect(cubit.state.isLoggedIn, isTrue);
      expect(cubit.state.user!.id, demoUser.id);
    });

    test("logout clears the user", () async {
      await cubit.login(email: demoEmail, password: demoPassword);
      await cubit.logout();

      expect(cubit.state.status, AuthStatus.signedOut);
      expect(cubit.state.user, isNull);
      expect(auth.currentUser, isNull);
    });

    test("profile edits are saved to the user's document", () async {
      await cubit.login(email: demoEmail, password: demoPassword);
      await cubit.updateProfile(phoneNumber: " 01099998888 ");

      expect(cubit.state.status, AuthStatus.profileUpdated);
      expect(cubit.state.user!.phoneNumber, "01099998888");
      expect(users.users[demoUser.id]!.phoneNumber, "01099998888");
    });
  });

  group("delete account", () {
    test(
      "asks for the password, then removes the profile and the login",
      () async {
        await cubit.login(
          email: demoEmail,
          password: demoPassword,
          rememberMe: true,
        );
        await cubit.deleteAccount(password: demoPassword);

        expect(cubit.state.status, AuthStatus.accountDeleted);
        expect(auth.calls.skipWhile((c) => c != "reauthenticate"), [
          "reauthenticate",
          "deleteAccount",
        ]);
        expect(users.users.containsKey(demoUser.id), isFalse);
        expect(await cubit.rememberedEmail(), isNull);
      },
    );

    test("a wrong password deletes nothing", () async {
      await cubit.login(email: demoEmail, password: demoPassword);
      await cubit.deleteAccount(password: "wrong");

      expect(cubit.state.status, AuthStatus.failure);
      expect(users.users.containsKey(demoUser.id), isTrue);
      expect(auth.calls, isNot(contains("deleteAccount")));
    });
  });

  group("first screen (screenRedirect)", () {
    test("onboarding -> login -> verify email -> shop", () async {
      final storage = AppLocalStorage();
      final fakeAuth = FakeAuthRepository();
      final deps = testDependencies(auth: fakeAuth);

      await storage.setRememberedEmail(null);
      expect(
        await deps.initialRoute(),
        anyOf(AppRoutes.onboardingScreens, AppRoutes.loginScreen),
      );

      await storage.setOnboardingSeen();
      expect(await deps.initialRoute(), AppRoutes.loginScreen);

      await fakeAuth.signUp(email: "x@mail.com", password: "Strong#123");
      expect(await deps.initialRoute(), AppRoutes.verifyEmailScreen);

      fakeAuth.verifyEmail("x@mail.com");
      expect(await deps.initialRoute(), AppRoutes.navigationMenu);
    });
  });

  group("AppException", () {
    test("maps Firebase, platform and format errors to readable text", () {
      expect(
        AppException.from(FirebaseAuthException(code: "weak-password")).message,
        contains("too weak"),
      );
      expect(
        AppException.from(
          FirebaseException(
            plugin: "cloud_firestore",
            code: "permission-denied",
          ),
        ).message,
        contains("permission"),
      );
      expect(
        AppException.from(PlatformException(code: "network_error")).code,
        "network_error",
      );
      expect(AppException.from(const FormatException()).code, "format");
      expect(
        AppException.from(StateError("x")).message,
        "Something went wrong. Please try again.",
      );
    });
  });
}
