import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/features/media/cubit/media_cubit.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/data/repositories/media/media_repository.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import 'admin_screens_test.dart' show close, pumpAdmin;

final _png = Uint8List(1000);

void main() {
  test("files are checked before they are sent", () {
    expect(MediaRepository.problemWith("a.png", 1000), isNull);
    expect(MediaRepository.problemWith("a.PDF", 1000), contains("not a JPG"));
    expect(MediaRepository.problemWith("a.jpg", 6 << 20), contains("5 MB"));
  });

  test(
    "upload into a folder; bad files are reported, the rest go on",
    () async {
      final repo = FakeMediaRepository(canUpload: true);
      final cubit = MediaCubit(repository: repo);
      await cubit.load();
      await cubit.upload([
        (name: "shoe.png", bytes: _png),
        (name: "notes.pdf", bytes: _png),
        (name: "shirt.webp", bytes: _png),
      ], MediaFolder.products);
      expect(cubit.state.items.length, 2);
      expect(cubit.state.doneMessage, "2 pictures uploaded");
      expect(cubit.state.errorMessage, contains("notes.pdf"));
      cubit.showFolder(MediaFolder.brands);
      expect(cubit.state.visible, isEmpty);
      cubit.showFolder(MediaFolder.products);
      expect(cubit.state.visible.length, 2);
      await cubit.remove(cubit.state.items.first);
      expect(repo.items.length, 1);
    },
  );

  testWidgets("without Cloudinary the page explains the setup", (tester) async {
    await pumpAdmin(
      tester,
      deps: adminTestDependencies(auth: FakeAuthRepository(signedIn: true)),
    );
    await tester.tap(find.text("Media").first);
    await settle(tester);
    expect(find.text("Uploads are not set up yet"), findsOneWidget);
    await close(tester);
  });

  testWidgets("an uploaded picture can be picked in a form", (tester) async {
    final media = FakeMediaRepository(
      canUpload: true,
      items: [
        const MediaModel(
          id: "m1",
          url: "assets/icons/brands/nike.png",
          folder: MediaFolder.brands,
          name: "nike-new.png",
        ),
      ],
    );
    final brands = fakeBrands();
    await pumpAdmin(
      tester,
      deps: adminTestDependencies(
        auth: FakeAuthRepository(signedIn: true),
        media: media,
        brands: brands,
      ),
    );
    await tester.tap(find.text("Brands").first);
    await settle(tester);
    await tester.tap(find.text("Create New Brand"));
    await settle(tester);
    await tester.enterText(find.bySemanticsLabel(RegExp("Brand Name")), "Nike");
    await tester.tap(find.text("Choose image"));
    await settle(tester);
    expect(find.text("Media library"), findsOneWidget);
    await tester.tap(find.bySemanticsLabel("nike.png"));
    await settle(tester);
    await tester.tap(find.text("Create"));
    await settle(tester);
    expect(brands.items.single.image, "assets/icons/brands/nike.png");
    await close(tester);
  });
}
