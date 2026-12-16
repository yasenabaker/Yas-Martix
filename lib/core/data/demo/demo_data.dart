import 'dart:math';

import 'package:yas_martix/core/data/demo/demo_media.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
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

  /// Extra products (ids "demo-product-..."), so the tables have several
  /// pages to test with.
  final List<ProductModel> products;

  /// The bundled pictures as Media library entries, in every folder.
  final List<MediaModel> media;

  const DemoData({
    required this.customers,
    required this.orders,
    required this.coupons,
    required this.banners,
    this.products = const [],
    this.media = const [],
  });

  static List<MediaModel> demoMedia() => [
    for (final (i, (folder, path, bytes, width, height))
        in demoMediaFiles.indexed)
      MediaModel(
        id: "${idPrefix}media-${(i + 1).toString().padLeft(3, "0")}",
        url: path,
        folder: folder,
        name: path.split("/").last,
        bytes: bytes,
        width: width,
        height: height,
      ),
  ];

  // (title, brand, categories, price, sale, stock, image, featured, about)
  static const List<
    (String, String, List<String>, double, double, int, String, bool, String)
  >
  _products = [
    (
      "Air Jordan Retro Orange",
      "jordan",
      ["shoes", "sports"],
      189,
      159,
      14,
      "NikeAirJOrdonOrange.png",
      true,
      "A bold orange take on the court classic, with a padded collar and a grippy rubber sole.",
    ),
    (
      "Air Jordan White & Red",
      "jordan",
      ["shoes", "sports"],
      199,
      0,
      9,
      "NikeAirJOrdonWhiteRed.png",
      false,
      "Clean white leather with red accents. Goes with jeans as well as with sportswear.",
    ),
    (
      "Air Jordan Single Orange",
      "jordan",
      ["shoes"],
      149,
      129,
      22,
      "NikeAirJordonSingleOrange.png",
      false,
      "A lighter low-top for every day, with breathable panels and a soft insole.",
    ),
    (
      "Nike Air Max Pulse",
      "nike",
      ["shoes", "sports"],
      139,
      0,
      31,
      "NikeAirMax.png",
      true,
      "Visible Air cushioning under the heel and a knit upper that moves with your foot.",
    ),
    (
      "Nike Court Green",
      "nike",
      ["shoes", "sports"],
      119,
      99,
      17,
      "NikeBasketballShoeGreenBlack.png",
      false,
      "Built for quick cuts on the court: firm heel, flexible forefoot, strong grip.",
    ),
    (
      "Nike Wildhorse 8",
      "nike",
      ["shoes", "sports"],
      129,
      0,
      12,
      "NikeWildhorse.png",
      false,
      "A trail shoe with a rock plate and deep lugs for dirt, sand and gravel.",
    ),
    (
      "Nike Revolution Runner",
      "nike",
      ["shoes", "sports"],
      89,
      75,
      40,
      "nike-shoes.png",
      false,
      "An easy running shoe with a soft foam sole, light enough for long walks too.",
    ),
    (
      "Adidas Street Runner",
      "adidas",
      ["shoes"],
      99,
      0,
      25,
      "nike-shoes.png",
      false,
      "Everyday trainers with a cushioned sole and a mesh upper that keeps feet cool.",
    ),
    (
      "Puma Velocity Trainer",
      "puma",
      ["shoes", "sports"],
      109,
      89,
      18,
      "NikeAirMax.png",
      false,
      "A springy trainer for the gym and short runs, with a wide stable base.",
    ),
    (
      "Zara Biker Leather Jacket",
      "zara",
      ["clothes"],
      159,
      139,
      8,
      "leather_jacket_2.png",
      true,
      "Soft faux leather with a diagonal zip, snap collar and quilted shoulders.",
    ),
    (
      "Zara Bomber Leather Jacket",
      "zara",
      ["clothes"],
      169,
      0,
      6,
      "leather_jacket_3.png",
      false,
      "A bomber cut with ribbed cuffs and hem and a warm lined inside.",
    ),
    (
      "Zara Classic Brown Jacket",
      "zara",
      ["clothes"],
      149,
      119,
      11,
      "leather_jacket_4.png",
      false,
      "A timeless brown jacket with two side pockets and an easy regular fit.",
    ),
    (
      "Zara Blue Collar Polo",
      "zara",
      ["clothes"],
      29,
      0,
      60,
      "tshirt_blue_collar.png",
      false,
      "Breathable cotton piqué with a ribbed collar. Smart enough for the office.",
    ),
    (
      "Zara Green Polo",
      "zara",
      ["clothes"],
      29,
      24,
      45,
      "tshirt_green_collar.png",
      false,
      "A fresh green polo in soft cotton that keeps its shape wash after wash.",
    ),
    (
      "Zara Red Polo",
      "zara",
      ["clothes"],
      29,
      0,
      38,
      "tshirt_red_collar.png",
      false,
      "Classic fit, two-button placket and a bright red that stays bright.",
    ),
    (
      "Zara Yellow Polo",
      "zara",
      ["clothes"],
      27,
      22,
      0,
      "tshirt_yellow_collar.png",
      false,
      "Sunny yellow cotton polo. Out of stock for now — back soon.",
    ),
    (
      "Zara Blue Crew T-Shirt",
      "zara",
      ["clothes"],
      19,
      0,
      70,
      "tshirt_blue_without_collar_front.png",
      false,
      "A plain crew-neck tee in combed cotton, the basic every wardrobe needs.",
    ),
    (
      "Zara Oxford Shirt",
      "zara",
      ["clothes"],
      45,
      39,
      26,
      "product-shirt.png",
      false,
      "A crisp Oxford shirt with a button-down collar for work or weekends.",
    ),
    (
      "Adidas Training Tee",
      "adidas",
      ["clothes", "sports"],
      25,
      0,
      55,
      "tshirt_green_collar.png",
      false,
      "Quick-dry fabric that pulls sweat away from the skin during training.",
    ),
    (
      "Puma Sport Polo",
      "puma",
      ["clothes", "sports"],
      32,
      27,
      30,
      "tshirt_blue_collar.png",
      false,
      "A stretchy sport polo with flat seams so nothing rubs while you move.",
    ),
    (
      "Samsung Galaxy S9 Plus",
      "samsung",
      ["electronics"],
      549,
      499,
      7,
      "samsung_s9_mobile_withback.png",
      true,
      "6.2-inch Infinity display, dual camera and all-day battery.",
    ),
    (
      "Samsung Galaxy S9 Midnight",
      "samsung",
      ["electronics"],
      479,
      0,
      5,
      "samsung_s9_mobile.png",
      false,
      "Compact flagship with a bright AMOLED screen and stereo speakers.",
    ),
    (
      "Samsung Galaxy S9 Coral",
      "samsung",
      ["electronics"],
      489,
      449,
      3,
      "samsung_s9_mobile_back.png",
      false,
      "The S9 in coral blue, with wireless charging and water resistance.",
    ),
    (
      "Tomi Puppy Food 2 kg",
      "tomi",
      ["animals"],
      18,
      0,
      90,
      "tomi_dogfood.png",
      false,
      "Small bites with the protein and calcium growing puppies need.",
    ),
    (
      "Tomi Adult Dog Food 10 kg",
      "tomi",
      ["animals"],
      54,
      48,
      34,
      "tomi_dogfood.png",
      false,
      "Balanced daily food for adult dogs, with chicken, rice and vitamins.",
    ),
    (
      "Tomi Senior Dog Food 5 kg",
      "tomi",
      ["animals"],
      33,
      0,
      20,
      "tomi_dogfood.png",
      false,
      "Easy to digest, with less fat and added joint care for older dogs.",
    ),
    (
      "Jordan Blue Low Sneaker",
      "jordan",
      ["shoes"],
      159,
      0,
      10,
      "NikeAirJordonSingleBlue.png",
      false,
      "A low-top Jordan in royal blue with a padded tongue and a cupsole.",
    ),
  ];

  /// The demo products, only for brands and categories the store has.
  static List<ProductModel> demoProducts(CatalogData catalog) {
    final brands = {for (final b in catalog.brands) b.id};
    final categories = {for (final c in catalog.categories) c.id};
    return [
      for (final (i, p) in _products.indexed)
        if (brands.contains(p.$2) && p.$3.every(categories.contains))
          ProductModel(
            id: "${idPrefix}product-${(i + 1).toString().padLeft(2, "0")}",
            title: p.$1,
            brandId: p.$2,
            categoryIds: p.$3,
            price: p.$4,
            salePrice: p.$5,
            stock: p.$6,
            images: ["assets/images/products/${p.$7}"],
            isFeatured: p.$8,
            description: p.$9,
            rating: 3.6 + (i * 7 % 14) / 10,
            reviewsCount: 3 + i * 5 % 40,
            soldQuantity: i * 3 % 25,
          ),
    ];
  }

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
    final products = [
      ...catalog.products,
      ...demoProducts(catalog),
    ].where((p) => p.isPublished).toList();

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
            // Each demo customer has their own illustrated picture.
            image:
                "assets/images/user/avatars/avatar_${(i % 12 + 1).toString().padLeft(2, "0")}.png",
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
    final targets = [
      "all-products",
      brand == null ? "" : "brand:${brand.id}",
      category == null ? "" : "category:${category.id}",
      "all-brands",
      "search",
      "",
    ];
    final banners = [
      for (final (i, image) in const [
        "banner_2.jpg",
        "banner_3.jpg",
        "banner_4.jpg",
        "promo-banner-1.png",
        "promo-banner-2.png",
        "promo-banner-3.png",
      ].indexed)
        BannerModel(
          id: "${idPrefix}banner-${i + 1}",
          image: "assets/images/banners/$image",
          target: targets[i],
          // One hidden banner, to test the Active switch.
          active: i != 5,
        ),
    ];

    return DemoData(
      customers: customers,
      orders: orders,
      coupons: demoCoupons,
      banners: banners,
      products: demoProducts(catalog),
      media: demoMedia(),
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
