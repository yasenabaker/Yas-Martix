import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/success_screen/success_screen.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/all_brands/presentation/screens/all_brands_screen.dart';
import 'package:yas_martix/features/all_brands/presentation/screens/brand_products_screen.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';
import 'package:yas_martix/features/bottom_nav_bar/cubits/navigation_cubit/navigation_menu_cubit.dart';
import 'package:yas_martix/features/cart/presentation/screens/cart_screen.dart';
import 'package:yas_martix/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:yas_martix/features/onboarding_screens/screens/onboarding_screens.dart';
import 'package:yas_martix/features/bottom_nav_bar/navigation_menu.dart';
import 'package:yas_martix/features/personalization/presentation/screens/address/add_new_address.dart';
import 'package:yas_martix/features/personalization/presentation/screens/address/address_screen.dart';
import 'package:yas_martix/features/order/presentation/screens/order_screen.dart';
import 'package:yas_martix/features/personalization/presentation/screens/profile/user_profile_screen.dart';
import 'package:yas_martix/features/product_details/presentation/screens/product_details_screen.dart';
import 'package:yas_martix/features/product_details/presentation/screens/product_reviews_screen.dart';
import 'package:yas_martix/features/sub_category/presentation/screens/sub_categories_screen.dart';

import '../../features/authentication/presentation/screens/forget_password_screen.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/reset_password_screen.dart';
import '../../features/authentication/presentation/screens/sign_up_screen.dart';
import '../../features/authentication/presentation/screens/verify_email_screen.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.loginScreen:
        return CupertinoPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );

      case AppRoutes.onboardingScreens:
        return CupertinoPageRoute(
          builder: (_) => const OnboardingScreens(),
          settings: settings,
        );

      case AppRoutes.signUpScreen:
        return CupertinoPageRoute(
          builder: (_) => const SignUpScreen(),
          settings: settings,
        );

      case AppRoutes.navigationMenu:
        return CupertinoPageRoute(
          builder: (_) => BlocProvider(
            create: (context) {
              final cubit = NavigationMenuCubit();
              cubit.goToPage(0);
              return cubit;
            },
            child: const NavigationMenu(),
          ),
          settings: settings,
        );

      case AppRoutes.successScreen:
        return CupertinoPageRoute(
          builder: (_) => const SuccessScreen(),
          settings: settings,
        );

      case AppRoutes.verifyEmailScreen:
        return CupertinoPageRoute(
          builder: (_) => const VerifyEmailScreen(),
          settings: settings,
        );

      case AppRoutes.forgetPassword:
        return CupertinoPageRoute(
          builder: (_) => const ForgetPasswordScreen(),
          settings: settings,
        );

      case AppRoutes.resetPassword:
        return CupertinoPageRoute(
          builder: (_) => const ResetPasswordScreen(),
          settings: settings,
        );

      case AppRoutes.userProfile:
        return CupertinoPageRoute(
          builder: (_) => const UserProfileScreen(),
          settings: settings,
        );

      case AppRoutes.address:
        return CupertinoPageRoute(
          builder: (_) => const AddressScreen(),
          settings: settings,
        );
      case AppRoutes.addNewAddress:
        return CupertinoPageRoute(
          builder: (_) => const AddNewAddress(),
          settings: settings,
        );

      case AppRoutes.cart:
        return CupertinoPageRoute(
          builder: (_) => const CartScreen(),
          settings: settings,
        );

      case AppRoutes.brandProducts:
        return CupertinoPageRoute(
          builder: (_) => const BrandProductsScreen(),
          settings: settings,
        );

      case AppRoutes.allProducts:
        return CupertinoPageRoute(
          builder: (_) => const AllProductsScreen(),
          settings: settings,
        );

      case AppRoutes.allBrands:
        return CupertinoPageRoute(
          builder: (_) => const AllBrandsScreen(),
          settings: settings,
        );

      case AppRoutes.subCategories:
        return CupertinoPageRoute(
          builder: (_) => const SubCategoriesScreen(),
          settings: settings,
        );

      case AppRoutes.checkout:
        return CupertinoPageRoute(
          builder: (_) => const CheckoutScreen(),
          settings: settings,
        );

      case AppRoutes.order:
        return CupertinoPageRoute(
          builder: (_) => const OrderScreen(),
          settings: settings,
        );
      
      case AppRoutes.productDetails:
        return CupertinoPageRoute(
          builder: (_) => const ProductDetailsScreen(),
          settings: settings,
        );

      case AppRoutes.productReviews:
        return CupertinoPageRoute(
          builder: (_) => const ProductReviewsScreen(),
          settings: settings,
        );

      default:
        return CupertinoPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text("No route defined for ${settings.name}")),
          ),
        );
    }
  }
}
