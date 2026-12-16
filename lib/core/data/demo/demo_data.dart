import 'dart:math';

import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/models/order_item_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';

/// A demo customer: their profile, when they signed up, their addresses.
class DemoCustomer {
  final UserModel user;
  final DateTime registeredAt;
  final List<AddressModel> addresses;

  const DemoCustomer({
    required this.user,
    required this.registeredAt,
    required this.addresses,
  });
}

/// Test data to try the panel and the app with: customers, addresses,
/// orders over the last six months, promo codes and home banners.
///
/// Everything is made from the real catalogue (same product ids and
/// prices, the store's tax and shipping), so the Orders price check
/// passes. Demo customers have ids starting with `demo-` and every demo
/// document has `isDemo: true`, so "Remove demo data" removes exactly
/// these and nothing real. Built with a fixed seed: the same catalogue
/// always gives the same data.
class DemoData {
  final List<DemoCustomer> customers;
  final List<OrderModel> orders;
  final List<CouponModel> coupons;
  final List<BannerModel> banners;

  const DemoData({
    required this.customers,
    required this.orders,
    required this.coupons,
    required this.banners,
  });

  static const String idPrefix = "demo-";

  static bool isDemoId(String id) => id.startsWith(idPrefix);

  static const List<(String, String, String, String)> _people = [
    ("Ahmed", "Hassan", "Cairo", "Nasr City"),
    ("Mona", "Adel", "Giza", "Dokki"),
    ("Omar", "Khaled", "Alexandria", "Smouha"),
    ("Sara", "Mahmoud", "Cairo", "Maadi"),
    ("Youssef", "Ibrahim", "Mansoura", "El Gomhoria"),
    ("Nour", "El-Sayed", "Cairo", "Heliopolis"),
    ("Karim", "Fathy", "Tanta", "El Bahr"),
    ("Hana", "Mostafa", "Giza", "Sheikh Zayed"),
    ("Mahmoud", "Ali", "Assiut", "El Hamra"),
    ("Laila", "Samir", "Alexandria", "Stanley"),
    ("Tarek", "Nabil", "Ismailia", "El Sheikh Zayed"),
    ("Farida", "Gamal", "Cairo", "New Cairo"),
  ];

  static const List<CouponModel> demoCoupons = [
    CouponModel(code: "YAS10", type: CouponType.percent, value: 10),
    CouponModel(
      code: "WELCOME20",
      type: CouponType.percent,
      value: 20,
      minimumOrder: 50,
    ),
    CouponModel(
      code: "EID50",
      type: CouponType.fixed,
      value: 50,
      minimumOrder: 300,
    ),
  ];

  static DemoData build(
    CatalogData catalog, {
    required DateTime now,
    StoreSettings settings = const StoreSettings(),
  }) {
    final random = Random(2026);
    final products = catalog.products.where((p) => p.isPublished).toList();

    final customers = <DemoCustomer>[
      for (final (i, (first, last, city, area)) in _people.indexed)
        DemoCustomer(
          user: UserModel(
            id: "${idPrefix}customer-${(i + 1).toString().padLeft(2, "0")}",
            firstName: first,
            lastName: last,
            userName:
                "${first.toLowerCase()}_${last.toLowerCase().replaceAll("-", "")}",
            email:
                "${first.toLowerCase()}.${last.toLowerCase().replaceAll("-", "")}@demo.yasmartix.com",
            phoneNumber: "010${(10000000 + i * 7654321) % 100000000}".padRight(
              11,
              "0",
            ),
          ),
          registeredAt: now.subtract(Duration(days: 20 + (i * 17) % 170)),
          addresses: [
            AddressModel(
              id: "home",
              name: "$first $last",
              phoneNumber: "010${(10000000 + i * 7654321) % 100000000}"
                  .padRight(11, "0"),
              street:
                  "${12 + i * 3} ${area == "Smouha" ? "Victor Emmanuel" : "El Tahrir"} St, $area",
              postalCode: "${11000 + i * 111}",
              city: city,
              state: city,
              country: "Egypt",
            ),
            if (i.isEven)
              AddressModel(
                id: "work",
                name: "$first $last (Work)",
                phoneNumber: "011${(20000000 + i * 1234567) % 100000000}"
                    .padRight(11, "0"),
                street: "${5 + i} Business Park, $area",
                postalCode: "${12000 + i * 37}",
                city: city,
                state: city,
                country: "Egypt",
              ),
          ],
        ),
    ];

    const statuses = [
      OrderStatus.delivered,
      OrderStatus.delivered,
      OrderStatus.delivered,
      OrderStatus.shipped,
      OrderStatus.processing,
      OrderStatus.pending,
      OrderStatus.cancelled,
    ];
    final orders = <OrderModel>[];
    if (products.isNotEmpty) {
      for (var n = 0; n < 36; n++) {
        final customer = customers[random.nextInt(customers.length)];
        final items = <OrderItemModel>[];
        for (var k = 0; k < 1 + random.nextInt(3); k++) {
          final product = products[random.nextInt(products.length)];
          final (color, size) = _option(product, random);
          if (items.any(
            (i) =>
                i.productId == product.id && i.color == color && i.size == size,
          )) {
            continue;
          }
          items.add(
            OrderItemModel(
              productId: product.id,
              title: product.title,
              image: product.thumbnail,
              brandId: product.brandId,
              color: color,
              size: size,
              quantity: 1 + random.nextInt(2),
              unitPrice: product.finalPriceFor(color, size),
            ),
          );
        }
        final subtotal = _round(
          items.fold<double>(0, (sum, i) => sum + i.totalPrice),
        );
        // Newer orders are more likely to still be on their way.
        final daysAgo = (n * 5 + random.nextInt(5)) % 175;
        final status = daysAgo < 4
            ? const [OrderStatus.pending, OrderStatus.processing][n % 2]
            : daysAgo < 10
            ? const [OrderStatus.processing, OrderStatus.shipped][n % 2]
            : statuses[random.nextInt(statuses.length)];
        final coupon = n % 5 == 0 ? demoCoupons.first : null;
        final orderDate = now.subtract(
          Duration(days: daysAgo, hours: random.nextInt(12)),
        );
        orders.add(
          OrderModel(
            id: "${idPrefix}order-${(n + 1).toString().padLeft(3, "0")}",
            userId: customer.user.id,
            items: items,
            address: customer.addresses.first,
            paymentMethod: PaymentMethod
                .values[random.nextInt(PaymentMethod.values.length)],
            subtotal: subtotal,
            shippingFee: settings.shippingFor(subtotal),
            taxFee: settings.taxFor(subtotal),
            discount: coupon?.discountFor(subtotal, orderDate) ?? 0,
            couponCode: coupon?.code ?? "",
            status: status,
            orderDate: orderDate,
          ),
        );
      }
    }

    final brand = catalog.brands.isEmpty ? null : catalog.brands.first;
    final category = catalog.categories.isEmpty
        ? null
        : catalog.categories.first;
    final banners = [
      const BannerModel(
        image: "assets/images/banners/banner_2.jpg",
        target: "all-products",
      ),
      BannerModel(
        image: "assets/images/banners/banner_3.jpg",
        target: brand == null ? "" : "brand:${brand.id}",
      ),
      BannerModel(
        image: "assets/images/banners/banner_4.jpg",
        target: category == null ? "" : "category:${category.id}",
      ),
    ];

    return DemoData(
      customers: customers,
      orders: orders,
      coupons: demoCoupons,
      banners: banners,
    );
  }

  /// A colour and size the product really sells.
  static (String?, String?) _option(ProductModel product, Random random) {
    if (product.isVariable) {
      final v = product.variations[random.nextInt(product.variations.length)];
      return (v.color, v.size);
    }
    return (
      product.colors.isEmpty
          ? null
          : product.colors[random.nextInt(product.colors.length)],
      product.sizes.isEmpty
          ? null
          : product.sizes[random.nextInt(product.sizes.length)],
    );
  }

  static double _round(double v) => double.parse(v.toStringAsFixed(2));
}
