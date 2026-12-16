import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/repositories/address/address_repository.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';
import 'package:yas_martix/core/data/repositories/authentication/auth_repository.dart';
import 'package:yas_martix/core/data/repositories/coupon/coupon_repository.dart';
import 'package:yas_martix/core/data/repositories/local_shop_repository.dart';
import 'package:yas_martix/core/data/repositories/media/media_repository.dart';
import 'package:yas_martix/core/data/repositories/pages/store_pages_repository.dart';
import 'package:yas_martix/core/data/repositories/settings/settings_repository.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';
import 'package:yas_martix/core/data/repositories/user/user_repository.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';

/// The admin panel's services, created once (tests pass fakes).
/// It shares the models and repositories with the customer app.
class AdminDependencies {
  final AuthRepository authRepository;
  final UserRepository userRepository;
  final AdminRepository adminRepository;
  final CrudRepository<CategoryModel> categoryRepository;
  final CrudRepository<BrandModel> brandRepository;
  final CrudRepository<ProductModel> productRepository;
  final AddressRepository addressRepository;
  final CrudRepository<BannerModel> bannerRepository;
  final CrudRepository<CouponModel> couponRepository;
  final MediaRepository mediaRepository;
  final SettingsRepository settingsRepository;
  final AppLocalStorage localStorage;

  /// Help, shipping, privacy, terms and about pages shown in the app.
  final StorePagesRepository storePagesRepository;

  /// The bundled catalogue used by "Load demo data".
  final ShopRepository sampleCatalog;

  const AdminDependencies({
    required this.authRepository,
    required this.userRepository,
    required this.adminRepository,
    required this.categoryRepository,
    required this.brandRepository,
    required this.productRepository,
    required this.addressRepository,
    required this.bannerRepository,
    required this.couponRepository,
    required this.mediaRepository,
    required this.settingsRepository,
    required this.localStorage,
    required this.sampleCatalog,
    this.storePagesRepository = const DefaultStorePagesRepository(),
  });

  factory AdminDependencies.firebase() => AdminDependencies(
    authRepository: FirebaseAuthRepository(),
    userRepository: FirestoreUserRepository(),
    adminRepository: FirestoreAdminRepository(),
    categoryRepository: FirestoreCrudRepository<CategoryModel>(
      collection: "categories",
      toJson: (category) => category.toJson(),
      fromJson: (id, data) => CategoryModel.fromJson({...data, "id": id}),
    ),
    brandRepository: FirestoreCrudRepository<BrandModel>(
      collection: "brands",
      toJson: (brand) => brand.toJson(),
      fromJson: (id, data) => BrandModel.fromJson({...data, "id": id}),
    ),
    productRepository: FirestoreCrudRepository<ProductModel>(
      collection: "products",
      toJson: (product) => product.toJson(),
      fromJson: (id, data) => ProductModel.fromJson({...data, "id": id}),
    ),
    addressRepository: FirestoreAddressRepository(),
    bannerRepository: FirestoreCrudRepository<BannerModel>(
      collection: "banners",
      toJson: (banner) => banner.toJson(),
      fromJson: BannerModel.fromJson,
    ),
    couponRepository: FirestoreCouponAdminRepository(),
    mediaRepository: CloudinaryMediaRepository(),
    settingsRepository: FirestoreSettingsRepository(),
    localStorage: AppLocalStorage(),
    sampleCatalog: LocalShopRepository(),
    storePagesRepository: FirestoreStorePagesRepository(),
  );
}
