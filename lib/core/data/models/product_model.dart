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
  });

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
  };

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json["id"] as String,
      title: json["title"] as String,
      brandId: json["brandId"] as String,
      categoryIds: List<String>.from(json["categoryIds"] as List),
      price: (json["price"] as num).toDouble(),
      salePrice: (json["salePrice"] as num? ?? 0).toDouble(),
      stock: json["stock"] as int,
      rating: (json["rating"] as num? ?? 0).toDouble(),
      reviewsCount: json["reviewsCount"] as int? ?? 0,
      isFeatured: json["isFeatured"] as bool? ?? false,
      description: json["description"] as String? ?? "",
      images: List<String>.from(json["images"] as List),
      colors: List<String>.from(json["colors"] as List? ?? const []),
      sizes: List<String>.from(json["sizes"] as List? ?? const []),
    );
  }
}
