class CategoryModel {
  final String id;
  final String name;
  final String image;
  final String banner;
  final bool isFeatured;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.image,
    required this.banner,
    this.isFeatured = false,
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "image": image,
    "banner": banner,
    "isFeatured": isFeatured,
  };

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json["id"] as String,
      name: json["name"] as String,
      image: json["image"] as String,
      banner: json["banner"] as String,
      isFeatured: json["isFeatured"] as bool? ?? false,
    );
  }
}
