import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yas_martix/core/data/models/product_variation_model.dart';

class ProductModel {
  final String id;
  final String title;
  final String brandId;
  final List<String> categoryIds;
  final double price;

  /// 0 means the product is not on sale.
  final double salePrice;
  final int stock;
  final double rating;
  final int reviewsCount;
  final bool isFeatured;
  final String description;
  final List<String> images;
  final List<String> colors;
  final List<String> sizes;

  /// Empty for a single product. For a variable product every colour and
  /// size combination for sale, each with its own stock; [stock] is their
  /// total and [colors] / [sizes] list the options (kept in sync by the
  /// admin form, so older app versions keep working).
  final List<ProductVariationModel> variations;

  /// Hidden products stay in the admin panel but not in the store.
  final bool isPublished;

  /// Units delivered, counted by the admin when an order is delivered.
  final int soldQuantity;
  final DateTime? createdAt;

  const ProductModel({
    required this.id,
    required this.title,
    required this.brandId,
    required this.categoryIds,
    required this.price,
    this.salePrice = 0,
    required this.stock,
    this.rating = 0,
    this.reviewsCount = 0,
    this.isFeatured = false,
    this.description = "",
    required this.images,
    this.colors = const [],
    this.sizes = const [],
    this.variations = const [],
    this.isPublished = true,
    this.soldQuantity = 0,
    this.createdAt,
  });

  bool get isVariable => variations.isNotEmpty;

  /// The variation for a colour and size, or null (single product, or a
  /// combination that is not for sale).
  ProductVariationModel? variationFor(String? color, String? size) {
    for (final v in variations) {
      if (v.matches(color, size)) return v;
    }
    return null;
  }

  /// Stock of what the customer picked.
  int stockFor(String? color, String? size) =>
      isVariable ? (variationFor(color, size)?.stock ?? 0) : stock;

  /// Price the customer pays for what they picked.
  double finalPriceFor(String? color, String? size) {
    final v = variationFor(color, size);
    if (v == null || v.price <= 0) return finalPrice;
    return v.salePrice > 0 && v.salePrice < v.price ? v.salePrice : v.price;
  }

  /// Regular (crossed-out) price for what the customer picked.
  double priceFor(String? color, String? size) {
    final v = variationFor(color, size);
    return v == null || v.price <= 0 ? price : v.price;
  }

  String get thumbnail => images.first;

  bool get isOnSale => salePrice > 0 && salePrice < price;

  bool get inStock => stock > 0;

  /// The price the customer actually pays.
  double get finalPrice => isOnSale ? salePrice : price;

  /// Discount percentage rounded to the nearest whole number, e.g. 25.
  int get discountPercentage =>
      isOnSale ? (((price - salePrice) / price) * 100).round() : 0;

  /// Firestore keeps the id as the document id, not inside the data.
  Map<String, dynamic> toJson() => {
    "title": title,
    "brandId": brandId,
    "categoryIds": categoryIds,
    "price": price,
    "salePrice": salePrice,
    "stock": stock,
    "rating": rating,
    "reviewsCount": reviewsCount,
    "isFeatured": isFeatured,
    "description": description,
    "images": images,
    "colors": colors,
    "sizes": sizes,
    "variations": [for (final v in variations) v.toJson()],
    "isPublished": isPublished,
    "soldQuantity": soldQuantity,
  };

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json["id"] as String,
      title: json["title"] as String,
      brandId: json["brandId"] as String,
      categoryIds: List<String>.from(json["categoryIds"] as List),
      price: (json["price"] as num).toDouble(),
      salePrice: (json["salePrice"] as num? ?? 0).toDouble(),
      stock: (json["stock"] as num).toInt(),
      rating: (json["rating"] as num? ?? 0).toDouble(),
      reviewsCount: (json["reviewsCount"] as num? ?? 0).toInt(),
      isFeatured: json["isFeatured"] as bool? ?? false,
      description: json["description"] as String? ?? "",
      images: List<String>.from(json["images"] as List),
      colors: List<String>.from(json["colors"] as List? ?? const []),
      sizes: List<String>.from(json["sizes"] as List? ?? const []),
      variations: [
        for (final v in json["variations"] as List? ?? const [])
          ProductVariationModel.fromJson(Map<String, dynamic>.from(v as Map)),
      ],
      isPublished: json["isPublished"] as bool? ?? true,
      soldQuantity: (json["soldQuantity"] as num? ?? 0).toInt(),
      createdAt: _date(json["createdAt"]),
    );
  }

  /// Firestore gives a Timestamp; tests may give a DateTime.
  static DateTime? _date(Object? value) => switch (value) {
    Timestamp t => t.toDate(),
    DateTime d => d,
    _ => null,
  };

  ProductModel copyWith({
    String? id,
    String? title,
    String? brandId,
    List<String>? categoryIds,
    double? price,
    double? salePrice,
    int? stock,
    bool? isFeatured,
    String? description,
    List<String>? images,
    List<String>? colors,
    List<String>? sizes,
    List<ProductVariationModel>? variations,
    bool? isPublished,
    int? soldQuantity,
    DateTime? createdAt,
  }) => ProductModel(
    id: id ?? this.id,
    title: title ?? this.title,
    brandId: brandId ?? this.brandId,
    categoryIds: categoryIds ?? this.categoryIds,
    price: price ?? this.price,
    salePrice: salePrice ?? this.salePrice,
    stock: stock ?? this.stock,
    rating: rating,
    reviewsCount: reviewsCount,
    isFeatured: isFeatured ?? this.isFeatured,
    description: description ?? this.description,
    images: images ?? this.images,
    colors: colors ?? this.colors,
    sizes: sizes ?? this.sizes,
    variations: variations ?? this.variations,
    isPublished: isPublished ?? this.isPublished,
    soldQuantity: soldQuantity ?? this.soldQuantity,
    createdAt: createdAt ?? this.createdAt,
  );
}
