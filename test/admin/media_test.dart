import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/admin/features/media/cubit/media_cubit.dart';
import 'package:yas_martix/admin/features/media/presentation/widgets/media_uploader.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/data/repositories/media/media_repository.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import '../helpers/ui_checks.dart';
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
      cubit.addPending([
        (name: "shoe.png", bytes: _png),
        (name: "notes.pdf", bytes: _png),
        (name: "shirt.webp", bytes: _png),
      ]);
      expect(cubit.state.pending.length, 2);
      expect(cubit.state.errorMessage, contains("notes.pdf"));
      expect(await cubit.upload(), isEmpty, reason: "no folder chosen yet");
      expect(cubit.state.errorMessage, contains("Select the folder"));
      cubit.setUploadFolder(MediaFolder.products);
      final added = await cubit.upload();
      expect(added.length, 2);
      expect(cubit.state.pending, isEmpty);
      expect(cubit.state.doneMessage, "2 pictures uploaded");
      await cubit.showFolder(MediaFolder.brands);
      expect(cubit.state.pageOf(MediaFolder.brands).items, isEmpty);
      await cubit.showFolder(MediaFolder.products);
      expect(cubit.state.pageOf(MediaFolder.products).items.length, 2);
      await cubit.remove(cubit.state.pageOf(MediaFolder.products).items.first);
      expect(repo.items.length, 1);
    },
  );

  test("a folder is read 20 at a time, and only once", () async {
    final repo = FakeMediaRepository(
      items: [
        for (var i = 0; i < 45; i++)
          MediaModel(
            id: "m${i.toString().padLeft(2, "0")}",
            url: "assets/icons/brands/nike.png",
            folder: MediaFolder.brands,
            name: "b$i.png",
          ),
      ],
    );
    final cubit = MediaCubit(repository: repo);
    await cubit.showFolder(MediaFolder.brands);
    expect(cubit.state.pageOf(MediaFolder.brands).items.length, 20);
    expect(cubit.state.pageOf(MediaFolder.brands).hasMore, isTrue);
    await cubit.loadMore(MediaFolder.brands);
    await cubit.loadMore(MediaFolder.brands);
    final page = cubit.state.pageOf(MediaFolder.brands);
    expect(page.items.length, 45);
    expect(page.hasMore, isFalse);
    expect({for (final m in page.items) m.id}.length, 45);
    final reads = repo.reads;
    await cubit.showFolder(MediaFolder.products);
    await cubit.showFolder(MediaFolder.brands);
    expect(repo.reads, reads + 1, reason: "brands are not read again");
  });

  test("ids sort newest first", () {
    final older = CloudinaryMediaRepository.newId(DateTime(2026, 1, 1));
    final newer = CloudinaryMediaRepository.newId(DateTime(2026, 6, 1));
    expect(newer.compareTo(older), lessThan(0));
  });

  testWidgets("upload from the page, open the picture, delete it", (
    tester,
  ) async {
    final media = FakeMediaRepository(canUpload: true);
    await pumpAdmin(
      tester,
      deps: adminTestDependencies(
        auth: FakeAuthRepository(signedIn: true),
        media: media,
      ),
    );
    await tester.tap(find.text("Media").first);
    await settle(tester);
    await tester.tap(find.text("Upload Images"));
    await settle(tester);
    // Files picked or dropped land in the cubit (the picker is native).
    final cubit = tester.element(find.byType(MediaUploader)).read<MediaCubit>();
    cubit.addPending([(name: "shoe.png", bytes: _png)]);
    await settle(tester);
    expect(find.text("Upload (1)"), findsOneWidget);
    // Without a folder it asks for one.
    await tester.tap(find.text("Upload (1)"));
    await settle(tester);
    expect(media.items, isEmpty);
    cubit.setUploadFolder(MediaFolder.products);
    await settle(tester);
    await tester.tap(find.text("Upload (1)"));
    await settle(tester);
    expect(media.items.single.name, "shoe.png");
    expect(find.text("1 picture uploaded"), findsOneWidget);

    // The new picture is in the Products folder; open it and delete it.
    cubit.showFolder(MediaFolder.products);
    await settle(tester);
    final tile = find.bySemanticsLabel("shoe.png").first;
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await settle(tester);
    expect(find.text("Copy URL"), findsOneWidget);
    expect(uiProblems(tester), isEmpty);
    await tester.tap(find.text("Delete Image"));
    await settle(tester);
    await tester.tap(find.text("Delete").last);
    await settle(tester);
    expect(media.items, isEmpty);
    await close(tester);
  });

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
    expect(uiProblems(tester), isEmpty);
    await tester.tap(find.bySemanticsLabel("nike-new.png"));
    await settle(tester);
    await tester.tap(find.text("Add"));
    await settle(tester);
    await tester.tap(find.text("Create"));
    await settle(tester);
    expect(brands.items.single.image, "assets/icons/brands/nike.png");
    expect(media.reads, 1, reason: "the picker read the folder once");
    await close(tester);
  });
}
