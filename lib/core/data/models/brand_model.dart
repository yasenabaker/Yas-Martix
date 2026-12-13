class BrandModel {
  final String id;
  final String name;
  final String image;
  final bool isFeatured;

  const BrandModel({
    required this.id,
    required this.name,
    required this.image,
    this.isFeatured = false,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    return BrandModel(
      id: json["id"] as String,
      name: json["name"] as String,
      image: json["image"] as String,
      isFeatured: json["isFeatured"] as bool? ?? false,
    );
  }
}
