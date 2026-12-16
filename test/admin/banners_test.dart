import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/features/banners/cubit/banner_form_cubit.dart';
import 'package:yas_martix/admin/features/banners/cubit/banners_cubit.dart';
import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/repositories/local_shop_repository.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import 'admin_screens_test.dart' show close, pumpAdmin;

const _nike = BrandModel(id: "nike", name: "Nike", image: "a.png");
const _banner = BannerModel(
  id: "b1",
  image: "assets/images/banners/banner_2.jpg",
  target: "brand:nike",
);

void main() {
  test("targets include brands and categories; removed ones say so", () async {
    final cubit = BannersCubit(
      repository: fakeBanners([
        _banner,
        _banner.copyWith(id: "b2", target: "brand:gone"),
      ]),
      brandRepository: fakeBrands([_nike]),
      categoryRepository: fakeCategories(),
    );
    await cubit.load();
    expect(cubit.targets["brand:nike"], "Brand: Nike");
    expect(cubit.targets[""], "No link");
    expect(cubit.targetLabel("brand:gone"), startsWith("Removed"));
    cubit.search("nike");
    expect(cubit.state.visible.single.id, "b1");
  });

  test("the form needs an image and a known target", () async {
    final repo = fakeBanners();
    final cubit = BannerFormCubit(repository: repo, targets: {"": "No link"});
    await cubit.save(image: "", target: "", active: true);
    expect(cubit.state.errorMessage, contains("image"));
    await cubit.save(image: "x.png", target: "brand:x", active: true);
    expect(cubit.state.errorMessage, contains("leads"));
    await cubit.save(image: "x.png", target: "", active: false);
    expect(repo.items.single.active, isFalse);
  });

  test("the bundled catalogue has no banners (the app shows its own)", () {
    final data = LocalShopRepository.parseCatalog(
      '{"categories":[],"brands":[],"products":[],"reviews":[]}',
    );
    expect(data.banners, isEmpty);
  });

  testWidgets("create a banner that opens a brand", (tester) async {
    final repo = fakeBanners();
    await pumpAdmin(
      tester,
      deps: adminTestDependencies(
        auth: FakeAuthRepository(signedIn: true),
        brands: fakeBrands([_nike]),
        banners: repo,
      ),
    );
    await tester.tap(find.text("Banners").first);
    await settle(tester);
    await tester.tap(find.text("Create New Banner"));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel(RegExp("^Choose banner image")));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel("banner_2.jpg"));
    await settle(tester);
    await tester.tap(find.textContaining(RegExp(r"^Add( \(\d+\))?$")).last);
    await settle(tester);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settle(tester);
    await tester.tap(find.text("Brand: Nike").last);
    await settle(tester);
    await tester.tap(find.text("Create"));
    await settle(tester);
    expect(repo.items.single.target, "brand:nike");
    expect(find.text("Banner created"), findsOneWidget);
    expect(find.text("Brand: Nike"), findsOneWidget);
    await close(tester);
  });
}
