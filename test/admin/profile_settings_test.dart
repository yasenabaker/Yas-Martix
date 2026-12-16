import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/features/profile/cubit/profile_cubit.dart';
import 'package:yas_martix/admin/features/settings/cubit/settings_cubit.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import 'admin_screens_test.dart' show close, pumpAdmin;

void main() {
  test("store settings: tax, shipping and free shipping", () {
    const s = StoreSettings(
      taxRate: 14,
      shippingFee: 50,
      freeShippingOver: 1000,
    );
    expect(s.taxFor(200), 28);
    expect(s.shippingFor(200), 50);
    expect(s.shippingFor(1000), 0);
    expect(s.shippingFor(0), 0);
    final summary = CheckoutCubit(
      couponRepository: FakeCouponRepository(),
    ).state.summary(200, s);
    expect(summary.total, 278);
  });

  test("settings are checked before saving", () async {
    final repo = FakeSettingsRepository();
    final cubit = SettingsCubit(repository: repo);
    await cubit.load();
    await cubit.save(
      storeName: "Yas",
      taxRate: "45",
      shippingFee: "5",
      freeShippingOver: "0",
    );
    expect(cubit.state.errorMessage, contains("0 to 30"));
    await cubit.save(
      storeName: "Yas Martix",
      taxRate: "14",
      shippingFee: "50",
      freeShippingOver: "1500",
    );
    expect(repo.settings.taxRate, 14);
    expect(cubit.state.saved, isTrue);
  });

  test("profile picture: uploaded to Users, its link saved", () async {
    final users = FakeUserRepository();
    const url =
        "https://res.cloudinary.com/inazwvpv/image/upload/v1/yas-martix/users/me.png";
    final media = FakeMediaRepository(canUpload: true, uploadUrl: url);
    final cubit = ProfileCubit(
      user: demoUser,
      userRepository: users,
      authRepository: FakeAuthRepository(signedIn: true),
      mediaRepository: media,
    );
    await cubit.uploadPicture("me.png", Uint8List(100));
    expect(cubit.state.user.image, url);
    expect(users.users[demoUser.id]!.image, url);
    expect(media.items.single.folder, MediaFolder.users);
    expect(cubit.state.doneMessage, "Profile picture updated");

    await cubit.uploadPicture("notes.pdf", Uint8List(100));
    expect(cubit.state.errorMessage, contains("not a JPG"));
    expect(cubit.state.user.image, url, reason: "the old picture stays");
  });

  test("store logo: uploaded to App, saved with the settings", () async {
    const url =
        "https://res.cloudinary.com/inazwvpv/image/upload/v1/yas-martix/app/logo.png";
    final repo = FakeSettingsRepository();
    final media = FakeMediaRepository(canUpload: true, uploadUrl: url);
    final cubit = SettingsCubit(repository: repo, mediaRepository: media);
    await cubit.load();
    await cubit.uploadLogo("logo.png", Uint8List(100));
    expect(cubit.state.settings.logo, url);
    expect(repo.settings.logo, url);
    expect(media.items.single.folder, MediaFolder.app);
    // Saving the other settings keeps the logo.
    await cubit.save(
      storeName: "Yas",
      taxRate: "14",
      shippingFee: "5",
      freeShippingOver: "0",
    );
    expect(repo.settings.logo, url);
    expect(
      StoreSettings.fromJson({"logo": "https://evil.com/l.png"}).logo,
      isEmpty,
    );
  });

  test("only Cloudinary https links are shown as pictures", () {
    expect(
      UserModel.isPictureUrl(
        "https://res.cloudinary.com/inazwvpv/image/upload/v1/a.png",
      ),
      isTrue,
    );
    for (final bad in [
      "http://res.cloudinary.com/inazwvpv/image/upload/a.png",
      "https://evil.com/res.cloudinary.com/image/upload/a.png",
      "javascript:alert(1)",
      "",
    ]) {
      expect(UserModel.isPictureUrl(bad), isFalse, reason: bad);
    }
    final user = UserModel.fromJson("u1", {
      "firstName": "A",
      "profilePicture": "https://evil.com/x.png",
    });
    expect(user.image, YImageStrings.user);
  });

  testWidgets("profile: change the name; the header shows it", (tester) async {
    await pumpAdmin(
      tester,
      deps: adminTestDependencies(auth: FakeAuthRepository(signedIn: true)),
    );
    await tester.tap(find.text("Profile").first);
    await settle(tester);
    expect(find.text("Profile Details"), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, "First Name"),
      "Tikno",
    );
    await tester.tap(find.text("Update Profile"));
    await settle(tester);
    expect(find.text("Profile updated"), findsOneWidget);
    expect(find.textContaining("Tikno"), findsWidgets);
    await tester.ensureVisible(find.text("Send reset email"));
    await tester.pump();
    await tester.tap(find.text("Send reset email"));
    await settle(tester);
    expect(find.textContaining("Password reset email sent"), findsOneWidget);
    await close(tester);
  });

  testWidgets("settings page saves", (tester) async {
    final repo = FakeSettingsRepository();
    await pumpAdmin(
      tester,
      deps: adminTestDependencies(
        auth: FakeAuthRepository(signedIn: true),
        settings: repo,
      ),
    );
    await tester.tap(find.text("Settings").first);
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, "Tax Rate (%)"),
      "14",
    );
    await tester.pump();
    expect(find.textContaining("tax \$14.00"), findsOneWidget);
    await tester.tap(find.text("Save Settings"));
    await settle(tester);
    expect(repo.settings.taxRate, 14);
    expect(find.text("Settings saved"), findsOneWidget);
    await close(tester);
  });
}
