import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/success_screen/success_screen.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/all_brands/presentation/screens/all_brands_screen.dart';
import 'package:yas_martix/features/all_brands/presentation/screens/brand_products_screen.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';
import 'package:yas_martix/features/all_products/presentation/screens/search_screen.dart';
import 'package:yas_martix/features/authentication/presentation/screens/forget_password_screen.dart';
import 'package:yas_martix/features/authentication/presentation/screens/login_screen.dart';
import 'package:yas_martix/features/authentication/presentation/screens/reset_password_screen.dart';
import 'package:yas_martix/features/authentication/presentation/screens/sign_up_screen.dart';
import 'package:yas_martix/features/authentication/presentation/screens/verify_email_screen.dart';
import 'package:yas_martix/features/bottom_nav_bar/cubits/navigation_cubit/navigation_menu_cubit.dart';
import 'package:yas_martix/features/bottom_nav_bar/navigation_menu.dart';
import 'package:yas_martix/features/cart/presentation/screens/cart_screen.dart';
import 'package:yas_martix/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:yas_martix/features/onboarding_screens/screens/onboarding_screens.dart';
import 'package:yas_martix/features/order/presentation/screens/order_screen.dart';
import 'package:yas_martix/features/personalization/presentation/screens/address/add_new_address.dart';
import 'package:yas_martix/features/personalization/presentation/screens/address/address_screen.dart';
import 'package:yas_martix/features/personalization/presentation/screens/profile/user_profile_screen.dart';
import 'package:yas_martix/features/product_details/cubits/product_details_cubit/product_details_cubit.dart';
import 'package:yas_martix/features/product_details/presentation/screens/product_details_screen.dart';
import 'package:yas_martix/features/product_details/presentation/screens/product_reviews_screen.dart';
import 'package:yas_martix/features/product_details/presentation/screens/write_review_screen.dart';
import 'package:yas_martix/features/store_info/presentation/screens/account_privacy_screen.dart';
import 'package:yas_martix/features/store_info/presentation/screens/my_coupons_screen.dart';
import 'package:yas_martix/features/store_info/presentation/screens/notifications_screen.dart';
import 'package:yas_martix/features/store_info/presentation/screens/payment_methods_screen.dart';
import 'package:yas_martix/features/store_info/presentation/screens/store_page_screen.dart';
import 'package:yas_martix/features/sub_category/presentation/screens/sub_categories_screen.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;

    Route<dynamic> page(Widget screen) =>
        CupertinoPageRoute(builder: (_) => screen, settings: settings);

    switch (settings.name) {
      case AppRoutes.loginScreen:
        return page(const LoginScreen());

      case AppRoutes.onboardingScreens:
        return page(const OnboardingScreens());

      case AppRoutes.signUpScreen:
        return page(const SignUpScreen());

      case AppRoutes.navigationMenu:
        return page(
          BlocProvider(
            create: (context) => NavigationMenuCubit()..goToPage(0),
            child: const NavigationMenu(),
          ),
        );

      case AppRoutes.successScreen:
        return page(
          SuccessScreen(
            args: args is SuccessScreenArgs
                ? args
                : SuccessScreenArgs.accountCreated(),
          ),
        );

      case AppRoutes.verifyEmailScreen:
        return page(const VerifyEmailScreen());

      case AppRoutes.forgetPassword:
        return page(const ForgetPasswordScreen());

      case AppRoutes.resetPassword:
        return page(ResetPasswordScreen(email: args is String ? args : ""));

      case AppRoutes.userProfile:
        return page(const UserProfileScreen());

      case AppRoutes.address:
        return page(const AddressScreen());

      case AppRoutes.addNewAddress:
        return page(const AddNewAddress());

      case AppRoutes.cart:
        return page(const CartScreen());

      case AppRoutes.checkout:
        return page(const CheckoutScreen());

      case AppRoutes.order:
        return page(const OrderScreen());

      case AppRoutes.search:
        return page(const SearchScreen());

      case AppRoutes.allBrands:
        return page(const AllBrandsScreen());

      case AppRoutes.allProducts when args is AllProductsArgs:
        return page(AllProductsScreen(args: args));

      case AppRoutes.brandProducts when args is BrandModel:
        return page(BrandProductsScreen(brand: args));

      case AppRoutes.subCategories when args is CategoryModel:
        return page(SubCategoriesScreen(category: args));

      case AppRoutes.productReviews when args is ProductModel:
        return page(ProductReviewsScreen(product: args));

      case AppRoutes.writeReview when args is ProductModel:
        return page(WriteReviewScreen(product: args));

      case AppRoutes.storePage when args is String:
        return page(StorePageScreen(pageId: args));

      case AppRoutes.paymentMethods:
        return page(const PaymentMethodsScreen());

      case AppRoutes.myCoupons:
        return page(const MyCouponsScreen());

      case AppRoutes.notifications:
        return page(const NotificationsScreen());

      case AppRoutes.accountPrivacy:
        return page(const AccountPrivacyScreen());

      case AppRoutes.productDetails when args is ProductModel:
        return page(
          BlocProvider(
            create: (_) => ProductDetailsCubit(args),
            child: ProductDetailsScreen(product: args),
          ),
        );

      default:
        return page(
          Scaffold(
            appBar: AppBar(),
            body: Center(child: Text("No route defined for ${settings.name}")),
          ),
        );
    }
  }
}
