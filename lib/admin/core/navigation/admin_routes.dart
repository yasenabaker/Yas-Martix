import 'package:flutter/widgets.dart';
import 'package:iconsax/iconsax.dart';

/// Every admin page, with its browser path (course videos 58-60).
class AdminRoutes {
  AdminRoutes._();

  static const String login = "/login";
  static const String dashboard = "/dashboard";
  static const String media = "/media";
  static const String banners = "/banners";
  static const String createBanner = "/banners/create";
  static const String editBanner = "/banners/edit";
  static const String products = "/products";
  static const String createProduct = "/products/create";
  static const String editProduct = "/products/edit";
  static const String categories = "/categories";
  static const String createCategory = "/categories/create";
  static const String editCategory = "/categories/edit";
  static const String brands = "/brands";
  static const String createBrand = "/brands/create";
  static const String editBrand = "/brands/edit";
  static const String customers = "/customers";
  static const String customerDetails = "/customers/details";
  static const String orders = "/orders";
  static const String orderDetails = "/orders/details";
  static const String coupons = "/coupons";
  static const String createCoupon = "/coupons/create";
  static const String editCoupon = "/coupons/edit";
  static const String pages = "/pages";
  static const String editPage = "/pages/edit";
  static const String profile = "/profile";
  static const String settings = "/settings";
}

class AdminMenuItem {
  final String route;
  final String label;
  final IconData icon;

  const AdminMenuItem(this.route, this.label, this.icon);
}

/// The sidebar, in the course's order.
class AdminMenu {
  AdminMenu._();

  static const List<AdminMenuItem> main = [
    AdminMenuItem(AdminRoutes.dashboard, "Dashboard", Iconsax.status),
    AdminMenuItem(AdminRoutes.media, "Media", Iconsax.image),
    AdminMenuItem(AdminRoutes.banners, "Banners", Iconsax.picture_frame),
    AdminMenuItem(AdminRoutes.products, "Products", Iconsax.shopping_bag),
    AdminMenuItem(AdminRoutes.categories, "Categories", Iconsax.category_2),
    AdminMenuItem(AdminRoutes.brands, "Brands", Iconsax.dcube),
    AdminMenuItem(AdminRoutes.customers, "Customers", Iconsax.profile_2user),
    AdminMenuItem(AdminRoutes.orders, "Orders", Iconsax.box),
    AdminMenuItem(AdminRoutes.coupons, "Coupons", Iconsax.ticket_discount),
  ];

  static const List<AdminMenuItem> other = [
    AdminMenuItem(AdminRoutes.pages, "Store Pages", Iconsax.document_text),
    AdminMenuItem(AdminRoutes.profile, "Profile", Iconsax.user),
    AdminMenuItem(AdminRoutes.settings, "Settings", Iconsax.setting_2),
  ];

  static String labelOf(String route) => [
    ...main,
    ...other,
  ].firstWhere((item) => item.route == route, orElse: () => main.first).label;
}
