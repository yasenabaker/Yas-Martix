import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/features/auth/cubit/admin_auth_cubit.dart';
import 'package:yas_martix/admin/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';

import '../helpers/fake_backend.dart';
import '../widgets/widget_test_helpers.dart';

void main() {
  group("AdminAuthCubit", () {
    AdminAuthCubit build(FakeAuthRepository auth, FakeAdminRepository admin) {
      final deps = adminTestDependencies(auth: auth, admin: admin);
      return AdminAuthCubit(
        authRepository: deps.authRepository,
        userRepository: deps.userRepository,
        adminRepository: deps.adminRepository,
        localStorage: deps.localStorage,
      );
    }

    test("an admin signs in", () async {
      final cubit = build(FakeAuthRepository(), FakeAdminRepository());
      await cubit.login(email: demoEmail, password: demoPassword);

      expect(cubit.state.isAdmin, isTrue);
      expect(cubit.state.admin!.email, demoEmail);
    });

    test("a customer account is refused and signed out again", () async {
      final auth = FakeAuthRepository();
      final cubit = build(auth, FakeAdminRepository(admins: {}));
      await cubit.login(email: demoEmail, password: demoPassword);

      expect(cubit.state.isAdmin, isFalse);
      expect(cubit.state.errorMessage, AdminAuthCubit.notAdmin);
      expect(auth.currentUser, isNull);
    });

    test("a wrong password shows the shared readable message", () async {
      final cubit = build(FakeAuthRepository(), FakeAdminRepository());
      await cubit.login(email: demoEmail, password: "nope");
      expect(cubit.state.errorMessage, "Incorrect email or password.");
    });

    test("a saved session is restored only for an admin", () async {
      final adminCubit = build(
        FakeAuthRepository(signedIn: true),
        FakeAdminRepository(),
      );
      await adminCubit.restoreSession();
      expect(adminCubit.state.isAdmin, isTrue);

      final auth = FakeAuthRepository(signedIn: true);
      final customerCubit = build(auth, FakeAdminRepository(admins: {}));
      await customerCubit.restoreSession();
      expect(customerCubit.state.status, AdminAuthStatus.signedOut);
      expect(auth.currentUser, isNull);
    });
  });

  group("DashboardCubit", () {
    test("loads stats and imports the sample catalogue once", () async {
      final admin = FakeAdminRepository();
      final cubit = DashboardCubit(
        adminRepository: admin,
        sampleCatalog: FakeShopRepository(),
      );
      await cubit.load();
      expect((cubit.state as DashboardLoaded).productCount, 0);

      expect(await cubit.importSampleCatalog(), isNull);
      expect((cubit.state as DashboardLoaded).productCount, greaterThan(0));
      expect(admin.imported!.categories, isNotEmpty);
    });

    test(
      "a failed import keeps the dashboard and returns the reason",
      () async {
        final admin = FakeAdminRepository()..failImport = true;
        final cubit = DashboardCubit(
          adminRepository: admin,
          sampleCatalog: FakeShopRepository(),
        );
        await cubit.load();
        expect(await cubit.importSampleCatalog(), contains("permission"));
        expect(cubit.state, isA<DashboardLoaded>());
      },
    );
  });

  group("FirestoreAdminRepository", () {
    late FakeFirebaseFirestore db;
    late FirestoreAdminRepository repo;

    setUp(() async {
      db = FakeFirebaseFirestore();
      repo = FirestoreAdminRepository(db: db);
      await db.collection("users").doc("boss").set({
        "firstName": "App",
        "role": "admin",
      });
      await db.collection("users").doc("alice").set({
        "firstName": "Alice",
        "createdAt": Timestamp.fromDate(DateTime(2026, 12, 1)),
      });
    });

    test("isAdmin reads the role", () async {
      expect(await repo.isAdmin("boss"), isTrue);
      expect(await repo.isAdmin("alice"), isFalse);
      expect(await repo.isAdmin("nobody"), isFalse);
    });

    test("admins are not listed as customers", () async {
      final customers = await repo.fetchCustomers();
      expect(customers.map((c) => c.user.id), ["alice"]);
      expect(customers.single.registeredAt, DateTime(2026, 12, 1));
    });

    test("importing writes every category, brand and product", () async {
      final sample = await FakeShopRepository().fetchCatalog();
      await repo.importCatalog(sample);

      expect(await repo.countProducts(), sample.products.length);
      expect((await db.collection("brands").get()).size, sample.brands.length);
      final product = await db
          .collection("products")
          .doc(sample.products.first.id)
          .get();
      expect(product.data()!["title"], sample.products.first.title);
    });
  });
}
