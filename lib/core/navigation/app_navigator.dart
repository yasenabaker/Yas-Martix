import 'package:flutter/material.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

/// Screens opened from many places. Each route and its argument
/// are written once here instead of in every card and list.
abstract final class AppNavigator {
  static void openProduct(BuildContext context, ProductModel product) =>
      YHelperFunctions.navigateToScreen(
        context,
        AppRoutes.productDetails,
        arguments: product,
      );

  static void openBrand(BuildContext context, BrandModel brand) =>
      YHelperFunctions.navigateToScreen(
        context,
        AppRoutes.brandProducts,
        arguments: brand,
      );

  static void writeReview(BuildContext context, ProductModel product) =>
      YHelperFunctions.navigateToScreen(
        context,
        AppRoutes.writeReview,
        arguments: product,
      );
}
