import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/features/categories/cubit/categories_cubit.dart';
import 'package:yas_martix/admin/features/categories/cubit/category_form_cubit.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import 'admin_screens_test.dart' show close, pumpAdmin;

const _shoes = CategoryModel(
  id: "shoes",
  name: "Shoes",
  image: "assets/icons/categories/icons8-shoes-64.png",
  banner: "",
  isFeatured: true,
);
const _sneakers = CategoryModel(
  id: "sneakers",
  name: "Sneakers",
  image: "assets/icons/categories/icons8-shoes-64.png",
  banner: "",
  parentId: "shoes",
);
const _toys = CategoryModel(
  id: "toys",
  name: "Toys",
  image: "assets/icons/categories/icons8-wooden-toy-car-50.png",
  banner: "",
);

List<CategoryModel> _sample() => [
  _shoes.copyWith(createdAt: DateTime(2026, 12, 1)),
  _sneakers.copyWith(createdAt: DateTime(2026, 12, 3)),
  _toys.copyWith(createdAt: DateTime(2026, 12, 2)),
];

void main() {
  group("CategoriesCubit (BaseListCubit)", () {
    late FakeCrudRepository<CategoryModel> repo;
    late FakeAdminRepository admin;
    late CategoriesCubit cubit;

    setUp(() async {
      repo = fakeCategories(_sample());
      admin = FakeAdminRepository();
      cubit = CategoriesCubit(repository: repo, adminRepository: admin);
      await cubit.load();
    });

    test("loads, searches and sorts", () {
      expect(cubit.state.visible.length, 3);

      cubit.search("  SNE ");
      expect(cubit.state.visible.map((c) => c.id), ["sneakers"]);

      cubit
        ..search("")
        ..sort(CategoriesCubit.dateColumn, false);
      expect(cubit.state.visible.map((c) => c.id), [
        "sneakers",
        "toys",
        "shoes",
      ]);
      cubit.sort(CategoriesCubit.nameColumn, true);
      expect(cubit.state.visible.first.name, "Shoes");
    });

    test("parent names come from the list", () {
      expect(cubit.parentName(_sneakers), "Shoes");
      expect(cubit.parentName(_shoes), "");
    });

    test("select all ticks only what the search shows", () {
      cubit
        ..search("toy")
        ..selectAllVisible(true);
      expect(cubit.state.selectedIds, {"toys"});
      cubit.selectAllVisible(false);
      expect(cubit.state.selectedIds, isEmpty);
    });

    test("a category with sub-categories is not deleted", () async {
      final reason = await cubit.delete([_shoes]);
      expect(reason, contains("sub-categories"));
      expect(repo.items.length, 3);
    });

    test("a category used by products is not deleted", () async {
      admin.productsInCategory["toys"] = 2;
      final reason = await cubit.delete([_toys]);
      expect(reason, contains("used by 2 products"));
      expect(repo.items.any((c) => c.id == "toys"), isTrue);
    });

    test("deleting ticked rows removes them and clears the ticks", () async {
      cubit
        ..toggleSelected(_sneakers, true)
        ..toggleSelected(_toys, true);
      final reason = await cubit.delete([_sneakers, _toys]);
      expect(reason, isNull);
      expect(cubit.state.all.map((c) => c.id), ["shoes"]);
      expect(cubit.state.selectedIds, isEmpty);
      expect(repo.items.length, 1);
    });

    test("a server error stops the delete and is reported", () async {
      repo.fail = true;
      expect(await cubit.delete([_toys]), contains("permission"));
      expect(cubit.state.all.length, 3);
    });

    test("upsert adds a new row first and replaces an edited one", () {
      cubit.upsert(_toys.copyWith(name: "Kids Toys"));
      expect(cubit.state.all.length, 3);
      expect(
        cubit.state.all.firstWhere((c) => c.id == "toys").name,
        "Kids Toys",
      );
      cubit.upsert(_toys.copyWith(id: "new", name: "Books"));
      expect(cubit.state.all.first.name, "Books");
    });
  });

  group("CategoryFormCubit", () {
    test("names are required, short and unique (any case)", () {
      final cubit = CategoryFormCubit(
        repository: fakeCategories(_sample()),
        existing: _sample(),
      );
      expect(cubit.validateName(" "), isNotNull);
      expect(cubit.validateName("x" * 51), isNotNull);
      expect(cubit.validateName("shoes"), contains("already exists"));
      expect(cubit.validateName("Books"), isNull);
    });

    test("editing keeps its own name valid", () {
      final cubit = CategoryFormCubit(
        repository: fakeCategories(_sample()),
        existing: _sample(),
        original: _shoes,
      );
      expect(cubit.validateName("Shoes"), isNull);
    });

    test("a category cannot be its own parent or its child's child", () {
      final cubit = CategoryFormCubit(
        repository: fakeCategories(_sample()),
        existing: _sample(),
        original: _shoes,
      );
      expect(cubit.parentOptions.map((c) => c.id), ["toys"]);
    });

    test("creates with a server id and date; image is required", () async {
      final repo = fakeCategories();
      final cubit = CategoryFormCubit(repository: repo, existing: const []);

      await cubit.save(
        name: "Books",
        image: "",
        banner: "",
        parentId: "",
        isFeatured: false,
      );
      expect(cubit.state.errorMessage, "Choose an image.");

      await cubit.save(
        name: " Books ",
        image: "a.png",
        banner: "",
        parentId: "",
        isFeatured: true,
      );
      expect(cubit.state.saved!.id, isNotEmpty);
      expect(cubit.state.saved!.name, "Books");
      expect(cubit.state.saved!.createdAt, isNotNull);
      expect(repo.items.single.isFeatured, isTrue);
    });

    test("an edit keeps the id and the creation date", () async {
      final original = _toys.copyWith(createdAt: DateTime(2026, 1, 1));
      final repo = fakeCategories([original]);
      final cubit = CategoryFormCubit(
        repository: repo,
        existing: [original],
        original: original,
      );
      await cubit.save(
        name: "Games",
        image: original.image,
        banner: "",
        parentId: "",
        isFeatured: true,
      );
      expect(repo.items.single.id, "toys");
      expect(repo.items.single.name, "Games");
      expect(repo.items.single.createdAt, DateTime(2026, 1, 1));
    });
  });

  group("FirestoreCrudRepository", () {
    test("create, read, update, delete on Firestore", () async {
      final db = FakeFirebaseFirestore();
      final repo = FirestoreCrudRepository<CategoryModel>(
        db: db,
        collection: "categories",
        toJson: (c) => c.toJson(),
        fromJson: (id, data) => CategoryModel.fromJson({...data, "id": id}),
      );
      final created = await repo.create(_toys.copyWith(id: ""));
      expect(created.id, isNotEmpty);
      expect(created.createdAt, isNotNull);

      await repo.update(created.id, created.copyWith(name: "Games"));
      final doc = (await db.collection("categories").doc(created.id).get())
          .data()!;
      expect(doc["name"], "Games");
      expect(doc.containsKey("updatedAt"), isTrue);
      expect(
        doc.containsKey("id"),
        isFalse,
        reason: "the id is the document id",
      );

      expect((await repo.fetchAll()).single.name, "Games");
      await repo.delete(created.id);
      expect(await repo.fetchAll(), isEmpty);
    });
  });

  group("categories pages", () {
    Future<FakeCrudRepository<CategoryModel>> open(WidgetTester tester) async {
      final repo = fakeCategories(_sample());
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(
          auth: FakeAuthRepository(signedIn: true),
          categories: repo,
        ),
      );
      await tester.tap(find.text("Categories"));
      await settle(tester);
      return repo;
    }

    testWidgets("the table lists categories with parent and search", (
      tester,
    ) async {
      await open(tester);
      expect(find.text("Shoes"), findsWidgets);
      expect(find.text("Sneakers"), findsOneWidget);
      expect(find.text("Toys"), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, "Search categories"),
        "toy",
      );
      await settle(tester);
      expect(find.text("Sneakers"), findsNothing);
      expect(find.text("Toys"), findsOneWidget);
      await close(tester);
    });

    testWidgets("create a category: errors first, then saved into the table", (
      tester,
    ) async {
      final repo = await open(tester);
      await tester.tap(find.text("Create New Category"));
      await settle(tester);
      expect(find.text("Dashboard"), findsWidgets);
      expect(find.text("Create Category"), findsWidgets);

      await tester.tap(find.text("Create"));
      await settle(tester);
      expect(find.text("Category name is required."), findsOneWidget);
      expect(find.text("Choose an image."), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, "Category Name"),
        "Books",
      );
      await tester.tap(find.text("Choose image").first);
      await settle(tester);
      await tester.tap(find.bySemanticsLabel("icons8-bowling-64.png"));
      await settle(tester);
      await tester.tap(find.textContaining(RegExp(r"^Add( \(\d+\))?$")).last);
      await settle(tester);
      await tester.tap(find.text("Create"));
      await settle(tester);

      expect(repo.items.any((c) => c.name == "Books"), isTrue);
      expect(find.text("Category created"), findsOneWidget);
      expect(find.text("Books"), findsOneWidget, reason: "back in the table");
      await close(tester);
    });

    testWidgets("edit a category from its row", (tester) async {
      final repo = await open(tester);
      await tester.tap(find.byTooltip("Edit").at(2)); // Toys
      await settle(tester);
      expect(find.text("Update Category"), findsWidgets);

      await tester.enterText(
        find.widgetWithText(TextFormField, "Category Name"),
        "Games",
      );
      await tester.tap(find.text("Update"));
      await settle(tester);

      expect(repo.items.firstWhere((c) => c.id == "toys").name, "Games");
      expect(find.text("Games"), findsOneWidget);
      await close(tester);
    });

    testWidgets("delete asks first; a parent category is refused", (
      tester,
    ) async {
      final repo = await open(tester);
      await tester.tap(find.byTooltip("Delete").first); // Shoes
      await settle(tester);
      expect(find.textContaining("cannot be undone"), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, "Delete"));
      await settle(tester);
      expect(find.textContaining("has sub-categories"), findsOneWidget);
      expect(repo.items.length, 3);

      await tester.tap(find.byTooltip("Delete").at(2)); // Toys
      await settle(tester);
      await tester.tap(find.text("Cancel"));
      await settle(tester);
      expect(repo.items.length, 3, reason: "cancel deletes nothing");
      await close(tester);
    });

    testWidgets("a form typed into the address bar opens the list", (
      tester,
    ) async {
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(
          auth: FakeAuthRepository(signedIn: true),
          categories: fakeCategories(_sample()),
        ),
      );
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushReplacementNamed(AdminRoutes.editCategory);
      await settle(tester);
      expect(find.text("Create New Category"), findsOneWidget);
      await close(tester);
    });
  });
}
