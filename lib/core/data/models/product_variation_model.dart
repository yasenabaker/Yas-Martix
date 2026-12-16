/// One sellable option of a variable product: a colour and/or size with its
/// own stock and, optionally, its own price (course videos 100-103).
///
/// The course lets the admin invent any attribute. The app only shows
/// colour and size pickers, so a variation is keyed by those two.
class ProductVariationModel {
  final String? color;
  final String? size;
  final int stock;

  /// 0 means "same as the product".
  final double price;

  /// 0 means not on sale.
  final double salePrice;

  /// Optional picture shown when this option is chosen.
  final String image;

  const ProductVariationModel({
    this.color,
    this.size,
    required this.stock,
    this.price = 0,
    this.salePrice = 0,
    this.image = "",
  });

  bool matches(String? color, String? size) =>
      (this.color ?? "") == (color ?? "") && (this.size ?? "") == (size ?? "");

  /// "Black / EU 42"
  String get label => [color, size].whereType<String>().join(" / ");

  Map<String, dynamic> toJson() => {
    "color": color,
    "size": size,
    "stock": stock,
    "price": price,
    "salePrice": salePrice,
    "image": image,
  };

  factory ProductVariationModel.fromJson(Map<String, dynamic> json) =>
      ProductVariationModel(
        color: json["color"] as String?,
        size: json["size"] as String?,
        stock: (json["stock"] as num? ?? 0).toInt(),
        price: (json["price"] as num? ?? 0).toDouble(),
        salePrice: (json["salePrice"] as num? ?? 0).toDouble(),
        image: json["image"] as String? ?? "",
      );

  ProductVariationModel copyWith({
    int? stock,
    double? price,
    double? salePrice,
    String? image,
  }) => ProductVariationModel(
    color: color,
    size: size,
    stock: stock ?? this.stock,
    price: price ?? this.price,
    salePrice: salePrice ?? this.salePrice,
    image: image ?? this.image,
  );
}
