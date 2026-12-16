import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:yas_martix/core/app/app_dependencies.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/order_stock.dart';
import 'package:yas_martix/core/data/demo/demo_data.dart';
import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/data/repositories/pages/store_pages_repository.dart';
import 'package:yas_martix/core/data/repositories/settings/settings_repository.dart';
import 'package:yas_martix/core/data/repositories/media/media_repository.dart';
import 'package:yas_martix/core/data/repositories/coupon/coupon_repository.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/admin/admin_dependencies.dart';
import 'package:yas_martix/core/data/repositories/address/address_repository.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';
import 'package:yas_martix/core/data/repositories/order/order_repository.dart';
import 'package:yas_martix/core/data/repositories/authentication/auth_repository.dart';
import 'package:yas_martix/core/data/repositories/user/user_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';
import 'package:yas_martix/core/utils/network/network_info.dart';

import '../widgets/widget_test_helpers.dart';

/// The account every test can sign in with.
const demoEmail = "yassin@yasmartix.com";
const demoPassword = "Secret#123";
const demoUser = UserModel(
  id: "demo-uid",
  firstName: "Yassin",
  lastName: "Abaker",
  userName: "yassin_abaker",
  email: demoEmail,
  phoneNumber: "01012345678",
);

class _Account {
  final String uid;
  final String email;
  String password;
  bool verified;
  _Account(this.uid, this.email, this.password, this.verified);
}

/// In-memory Firebase Auth that fails the same way the real one does
/// (errors go through [AppException.from], like the real repository).
class FakeAuthRepository implements AuthRepository {
  final Map<String, _Account> _accounts = {};
  _Account? _current;
  int _nextId = 1;

  /// Records calls so tests can check their order.
  final List<String> calls = [];
  int verificationEmailsSent = 0;
  final List<String> resetEmailsSent = [];

  FakeAuthRepository({bool withDemoAccount = true, bool signedIn = false}) {
    if (withDemoAccount) {
      _accounts[demoEmail] = _Account(
        demoUser.id,
        demoEmail,
        demoPassword,
        true,
      );
      if (signedIn) _current = _accounts[demoEmail];
    }
  }

  Never _fail(String code) =>
      throw AppException.from(FirebaseAuthException(code: code));

  AuthUser _map(_Account a) =>
      AuthUser(uid: a.uid, email: a.email, emailVerified: a.verified);

  /// Simulates the user clicking the link in the verification email.
  void verifyEmail(String email) => _accounts[email]!.verified = true;

  @override
  AuthUser? get currentUser => _current == null ? null : _map(_current!);

  @override
  Future<AuthUser?> waitForSession() async => currentUser;

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
  }) async {
    calls.add("signUp");
    if (_accounts.containsKey(email)) _fail("email-already-in-use");
    final account = _Account("uid-${_nextId++}", email, password, false);
    _accounts[email] = account;
    _current = account;
    return _map(account);
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    calls.add("signIn");
    final account = _accounts[email.trim()];
    if (account == null || account.password != password) {
      _fail("invalid-credential");
    }
    _current = account;
    return _map(account);
  }

  @override
  Future<void> sendEmailVerification() async {
    calls.add("sendEmailVerification");
    verificationEmailsSent++;
  }

  @override
  Future<AuthUser?> reloadUser() async => currentUser;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    calls.add("sendPasswordResetEmail");
    resetEmailsSent.add(email.trim());
  }

  @override
  Future<void> reauthenticate({required String password}) async {
    calls.add("reauthenticate");
    if (_current == null) _fail("user-mismatch");
    if (_current!.password != password) _fail("invalid-credential");
  }

  @override
  Future<void> deleteAccount() async {
    calls.add("deleteAccount");
    if (_current == null) return;
    _accounts.remove(_current!.email);
    _current = null;
  }

  @override
  Future<void> signOut() async {
    calls.add("signOut");
    _current = null;
  }
}

/// In-memory `users` collection.
class FakeUserRepository implements UserRepository {
  final Map<String, UserModel> users = {};
  bool failOnSave = false;
  final List<String> calls = [];

  FakeUserRepository({bool withDemoUser = true}) {
    if (withDemoUser) users[demoUser.id] = demoUser;
  }

  @override
  Future<void> saveUser(UserModel user) async {
    calls.add("saveUser");
    if (failOnSave) {
      throw const AppException("You don't have permission to do this.");
    }
    users[user.id] = user;
  }

  @override
  Future<UserModel?> fetchUser(String uid) async => users[uid];

  @override
  Future<void> updateFields(String uid, Map<String, String> fields) async {
    final user = users[uid]!;
    users[uid] = user.copyWith(
      firstName: fields["firstName"],
      lastName: fields["lastName"],
      userName: fields["userName"],
      phoneNumber: fields["phoneNumber"],
      image: fields["profilePicture"],
    );
  }

  @override
  Future<void> deleteUser(String uid) async {
    calls.add("deleteUser");
    users.remove(uid);
  }
}

/// Two saved addresses for the demo user, like a returning customer.
const demoAddresses = [
  AddressModel(
    id: "a1",
    name: "Yassin Abaker",
    phoneNumber: "01012345678",
    street: "12 Tahrir Street",
    postalCode: "11511",
    city: "Cairo",
    state: "Cairo",
    country: "Egypt",
  ),
  AddressModel(
    id: "a2",
    name: "Yassin Abaker",
    phoneNumber: "01098765432",
    street: "45 Corniche Road",
    postalCode: "21500",
    city: "Alexandria",
    state: "Alexandria",
    country: "Egypt",
  ),
];

/// In-memory `users/{uid}/addresses`.
class FakeAddressRepository implements AddressRepository {
  final Map<String, List<AddressModel>> byUser = {};
  final Map<String, String?> selected = {};
  bool fail = false;
  int _nextId = 1;

  FakeAddressRepository({bool withDemoAddresses = true}) {
    if (withDemoAddresses) {
      byUser[demoUser.id] = [...demoAddresses];
      selected[demoUser.id] = demoAddresses.first.id;
    }
  }

  void _maybeFail() {
    if (fail) throw const AppException("You don't have permission to do this.");
  }

  @override
  Future<({List<AddressModel> addresses, String? selectedId})> fetch(
    String uid,
  ) async {
    _maybeFail();
    return (addresses: [...?byUser[uid]], selectedId: selected[uid]);
  }

  @override
  Future<AddressModel> add(String uid, AddressModel address) async {
    _maybeFail();
    final saved = address.copyWith(id: "new-${_nextId++}");
    byUser.putIfAbsent(uid, () => []).add(saved);
    selected[uid] = saved.id;
    return saved;
  }

  @override
  Future<void> select(String uid, String addressId) async {
    _maybeFail();
    selected[uid] = addressId;
  }

  @override
  Future<void> delete(String uid, String addressId) async {
    _maybeFail();
    byUser[uid]?.removeWhere((a) => a.id == addressId);
    if (selected[uid] == addressId) selected[uid] = null;
  }
}

/// In-memory `orders`.
class FakeOrderRepository implements OrderRepository {
  final List<OrderModel> orders = [];
  bool fail = false;
  int _nextId = 1;

  @override
  Future<List<OrderModel>> fetchUserOrders(String uid) async =>
      orders.where((o) => o.userId == uid).toList().reversed.toList();

  @override
  Future<OrderModel> placeOrder(OrderModel order) async {
    if (fail) throw const AppException("You don't have permission to do this.");
    final saved = OrderModel(
      id: "order${_nextId++}abc",
      userId: order.userId,
      items: order.items,
      address: order.address,
      paymentMethod: order.paymentMethod,
      subtotal: order.subtotal,
      shippingFee: order.shippingFee,
      taxFee: order.taxFee,
      discount: order.discount,
      orderDate: DateTime.now(),
    );
    orders.add(saved);
    return saved;
  }
}

/// In-memory admin side of Firestore. [admins] holds admin uids.
class FakeAdminRepository implements AdminRepository {
  final Set<String> admins;
  final List<OrderModel> orders;
  final List<CustomerRecord> customers;
  int productCount;
  CatalogData? imported;
  bool failImport = false;

  /// Products whose stock orders change (see [updateOrderStatus]).
  final List<ProductModel> products = [];

  FakeAdminRepository({
    Set<String>? admins,
    List<OrderModel>? orders,
    List<CustomerRecord>? customers,
    this.productCount = 0,
  }) : admins = admins ?? {demoUser.id},
       orders = [...?orders],
       customers = [...?customers];

  @override
  Future<bool> isAdmin(String uid) async => admins.contains(uid);

  @override
  Future<List<OrderModel>> fetchAllOrders() async => [...orders];

  @override
  Future<List<CustomerRecord>> fetchCustomers() async => [...customers];

  @override
  Future<int> countProducts() async => productCount;

  /// Products per category id, for the "category in use" check.
  final Map<String, int> productsInCategory = {};

  /// Products per brand id, for the "brand in use" check.
  final Map<String, int> productsOfBrand = {};

  @override
  Future<int> countProductsOfBrand(String brandId) async =>
      productsOfBrand[brandId] ?? 0;

  @override
  Future<int> countProductsInCategory(String categoryId) async =>
      productsInCategory[categoryId] ?? 0;

  @override
  Future<void> importCatalog(CatalogData catalog) async {
    if (failImport) {
      throw const AppException("You don't have permission to do this.");
    }
    imported = catalog;
    productCount = catalog.products.length;
  }

  @override
  Future<OrderModel> updateOrderStatus(
    OrderModel order,
    OrderStatus status,
  ) async {
    final index = orders.indexWhere((o) => o.id == order.id);
    final current = index == -1 ? order : orders[index];
    final sign = DemoData.isDemoId(order.id)
        ? 0
        : OrderStock.direction(current.status, status);
    final changed = [
      for (final p in products) OrderStock.apply(p, current.items, sign),
    ];
    products
      ..clear()
      ..addAll(changed);
    final updated = current.copyWith(status: status);
    if (index != -1) orders[index] = updated;
    return updated;
  }

  DemoData? demo;

  @override
  Future<void> loadDemoData(DemoData data) async {
    demo = data;
    customers.addAll([
      for (final c in data.customers)
        CustomerRecord(user: c.user, registeredAt: c.registeredAt),
    ]);
    orders.addAll(data.orders);
    productCount += data.products.length;
  }

  @override
  Future<void> removeDemoData() async {
    customers.removeWhere((c) => DemoData.isDemoId(c.user.id));
    orders.removeWhere((o) => DemoData.isDemoId(o.id));
    productCount -= demo?.products.length ?? 0;
  }

  @override
  Future<void> deleteOrder(String id) async =>
      orders.removeWhere((o) => o.id == id);
}

/// In-memory admin collection; [idOf] and [withId] read and set ids.
class FakeCrudRepository<T> implements CrudRepository<T> {
  final List<T> items;
  final String Function(T item) idOf;
  final T Function(T item, String id, DateTime createdAt) withId;
  bool fail = false;
  int _next = 1;

  FakeCrudRepository({List<T>? items, required this.idOf, required this.withId})
    : items = items ?? [];

  void _maybeFail() {
    if (fail) throw const AppException("You don't have permission to do this.");
  }

  @override
  Future<List<T>> fetchAll() async {
    _maybeFail();
    return [...items];
  }

  @override
  Future<T> create(T item) async {
    _maybeFail();
    final saved = withId(item, "new${_next++}", DateTime(2026, 12, 16));
    items.add(saved);
    return saved;
  }

  @override
  Future<void> update(String id, T item) async {
    _maybeFail();
    final index = items.indexWhere((i) => idOf(i) == id);
    items[index] = item;
  }

  @override
  Future<void> delete(String id) async {
    _maybeFail();
    items.removeWhere((i) => idOf(i) == id);
  }
}

FakeCrudRepository<BrandModel> fakeBrands([List<BrandModel>? items]) =>
    FakeCrudRepository<BrandModel>(
      items: items,
      idOf: (b) => b.id,
      withId: (b, id, at) => b.copyWith(id: id, createdAt: at),
    );

FakeCrudRepository<CategoryModel> fakeCategories([
  List<CategoryModel>? items,
]) => FakeCrudRepository<CategoryModel>(
  items: items,
  idOf: (c) => c.id,
  withId: (c, id, at) => c.copyWith(id: id, createdAt: at),
);

FakeCrudRepository<ProductModel> fakeProducts([List<ProductModel>? items]) =>
    FakeCrudRepository<ProductModel>(
      items: items,
      idOf: (p) => p.id,
      withId: (p, id, at) => p.copyWith(id: id, createdAt: at),
    );

FakeCrudRepository<BannerModel> fakeBanners([List<BannerModel>? items]) =>
    FakeCrudRepository<BannerModel>(
      items: items,
      idOf: (b) => b.id,
      withId: (b, id, at) => b.copyWith(id: id, createdAt: at),
    );

/// The two codes the course's demo used, now as admin-made coupons.
class FakeCouponRepository implements CouponRepository {
  final Map<String, CouponModel> coupons = {
    "YAS10": const CouponModel(
      code: "YAS10",
      type: CouponType.percent,
      value: 10,
    ),
    "WELCOME20": const CouponModel(
      code: "WELCOME20",
      type: CouponType.percent,
      value: 20,
    ),
  };

  @override
  Future<CouponModel?> find(String code) async =>
      coupons[CouponModel.normalize(code)];
}

FakeCrudRepository<CouponModel> fakeCoupons([List<CouponModel>? items]) =>
    FakeCrudRepository<CouponModel>(
      items: items,
      idOf: (c) => c.code,
      withId: (c, id, at) => c.copyWith(createdAt: at),
    );

/// The Media library in memory. Uploaded files get a bundled picture as
/// their "link", so tests show real images without the network.
class FakeMediaRepository implements MediaRepository {
  @override
  bool canUpload;
  final List<MediaModel> items;
  int _next = 1;

  /// The "link" an upload gets (a bundled picture by default).
  final String uploadUrl;

  FakeMediaRepository({
    this.canUpload = false,
    List<MediaModel>? items,
    this.uploadUrl = "assets/images/products/NikeAirMax.png",
  }) : items = items ?? [];

  /// How many pages were read (to check nothing is read twice).
  int reads = 0;

  @override
  Future<List<MediaModel>> fetchPage(
    MediaFolder folder, {
    String? afterId,
  }) async {
    reads++;
    final inFolder = items.where((m) => m.folder == folder).toList();
    final start = afterId == null
        ? 0
        : inFolder.indexWhere((m) => m.id == afterId) + 1;
    return inFolder.skip(start).take(MediaRepository.pageSize).toList();
  }

  @override
  Future<MediaModel> upload({
    required Uint8List bytes,
    required String name,
    required MediaFolder folder,
  }) async {
    final problem = MediaRepository.problemWith(name, bytes.length);
    if (problem != null) throw AppException(problem);
    final item = MediaModel(
      id: "m${_next++}",
      url: uploadUrl,
      folder: folder,
      name: name,
      bytes: bytes.length,
      createdAt: DateTime(2026, 12, 16),
    );
    items.insert(0, item);
    return item;
  }

  @override
  Future<void> remove(MediaModel item) async =>
      items.removeWhere((m) => m.id == item.id);
}

class FakeSettingsRepository implements SettingsRepository {
  StoreSettings settings;
  FakeSettingsRepository([this.settings = const StoreSettings()]);

  @override
  Future<StoreSettings> fetch() async => settings;

  @override
  Future<void> save(StoreSettings settings) async => this.settings = settings;
}

class FakeNetworkInfo implements NetworkInfo {
  bool connected;
  FakeNetworkInfo({this.connected = true});

  @override
  Future<bool> isConnected() async => connected;
}

/// Everything the app needs, in memory. By default the demo user is
/// signed in and the onboarding was already seen, like a returning user.
AppDependencies testDependencies({
  bool signedIn = true,
  FakeAuthRepository? auth,
  FakeUserRepository? users,
  FakeNetworkInfo? network,
  FakeAddressRepository? addresses,
  FakeOrderRepository? orders,
  FakeCouponRepository? coupons,
}) {
  // Every app start is a fresh device: no saved cart, wishlist or email
  // from an earlier test (TEST-03). Cleared before the storage is created.
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  return AppDependencies(
    authRepository: auth ?? FakeAuthRepository(signedIn: signedIn),
    addressRepository: addresses ?? FakeAddressRepository(),
    couponRepository: coupons ?? FakeCouponRepository(),
    orderRepository: orders ?? FakeOrderRepository(),
    userRepository: users ?? FakeUserRepository(),
    shopRepository: FakeShopRepository(),
    networkInfo: network ?? FakeNetworkInfo(),
    localStorage: AppLocalStorage(),
  );
}

/// The admin panel's services, in memory. The demo account is an admin.
AdminDependencies adminTestDependencies({
  FakeAuthRepository? auth,
  FakeAdminRepository? admin,
  FakeCrudRepository<CategoryModel>? categories,
  FakeCrudRepository<BrandModel>? brands,
  FakeCrudRepository<ProductModel>? products,
  FakeAddressRepository? addresses,
  FakeCrudRepository<BannerModel>? banners,
  FakeCrudRepository<CouponModel>? coupons,
  FakeMediaRepository? media,
  FakeSettingsRepository? settings,
  StorePagesRepository? pages,
}) {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  return AdminDependencies(
    storePagesRepository: pages ?? const DefaultStorePagesRepository(),
    authRepository: auth ?? FakeAuthRepository(),
    userRepository: FakeUserRepository(),
    adminRepository: admin ?? FakeAdminRepository(),
    categoryRepository: categories ?? fakeCategories(),
    brandRepository: brands ?? fakeBrands(),
    productRepository: products ?? fakeProducts(),
    addressRepository: addresses ?? FakeAddressRepository(),
    bannerRepository: banners ?? fakeBanners(),
    couponRepository: coupons ?? fakeCoupons(),
    mediaRepository: media ?? FakeMediaRepository(),
    settingsRepository: settings ?? FakeSettingsRepository(),
    localStorage: AppLocalStorage(),
    sampleCatalog: FakeShopRepository(),
  );
}
