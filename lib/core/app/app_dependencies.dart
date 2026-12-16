import 'package:yas_martix/core/data/repositories/address/address_repository.dart';
import 'package:yas_martix/core/data/repositories/authentication/auth_repository.dart';
import 'package:yas_martix/core/data/repositories/coupon/coupon_repository.dart';
import 'package:yas_martix/core/data/repositories/order/order_repository.dart';
import 'package:yas_martix/core/data/repositories/firestore_shop_repository.dart';
import 'package:yas_martix/core/data/repositories/local_shop_repository.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';
import 'package:yas_martix/core/data/repositories/pages/store_pages_repository.dart';
import 'package:yas_martix/core/data/repositories/user/user_repository.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';
import 'package:yas_martix/core/utils/network/network_info.dart';

/// App-wide services, created once at start-up (the course's
/// GeneralBindings). Tests pass fakes through the same object.
class AppDependencies {
  final AuthRepository authRepository;
  final AddressRepository addressRepository;
  final CouponRepository couponRepository;
  final OrderRepository orderRepository;
  final UserRepository userRepository;
  final ShopRepository shopRepository;
  final NetworkInfo networkInfo;
  final AppLocalStorage localStorage;

  /// Help, shipping, privacy, terms and about, written in the admin panel.
  final StorePagesRepository storePagesRepository;

  const AppDependencies({
    required this.authRepository,
    required this.addressRepository,
    required this.couponRepository,
    required this.orderRepository,
    required this.userRepository,
    required this.shopRepository,
    required this.networkInfo,
    required this.localStorage,
    this.storePagesRepository = const DefaultStorePagesRepository(),
  });

  /// Production: Firebase Auth + Firestore (catalogue included; the
  /// bundled sample shows until the admin imports one).
  factory AppDependencies.firebase() => AppDependencies(
    authRepository: FirebaseAuthRepository(),
    addressRepository: FirestoreAddressRepository(),
    couponRepository: FirestoreCouponRepository(),
    orderRepository: FirestoreOrderRepository(),
    userRepository: FirestoreUserRepository(),
    shopRepository: FirestoreShopRepository(fallback: LocalShopRepository()),
    networkInfo: ConnectivityNetworkInfo(),
    localStorage: AppLocalStorage(),
    storePagesRepository: FirestoreStorePagesRepository(),
  );

  /// The course's screenRedirect: picks the first screen while the
  /// native splash is still showing.
  Future<String> initialRoute() async {
    if (!await localStorage.isOnboardingSeen()) {
      return AppRoutes.onboardingScreens;
    }
    final account = await authRepository.waitForSession();
    if (account == null) return AppRoutes.loginScreen;
    if (!account.emailVerified) return AppRoutes.verifyEmailScreen;
    return AppRoutes.navigationMenu;
  }
}
