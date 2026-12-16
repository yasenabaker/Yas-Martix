import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  final String id;
  final String name;
  final String image;
  final String banner;
  final bool isFeatured;

  /// The parent category's id; empty for a top-level category.
  final String parentId;

  /// Set by the server when the admin creates it; null for older data.
  final DateTime? createdAt;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.image,
    required this.banner,
    this.isFeatured = false,
    this.parentId = "",
    this.createdAt,
  });

  /// `createdAt` is written by the repository with the server's clock.
  Map<String, dynamic> toJson() => {
    "name": name,
    "image": image,
    "banner": banner,
    "isFeatured": isFeatured,
    "parentId": parentId,
  };

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final created = json["createdAt"];
    return CategoryModel(
      id: json["id"] as String,
      name: json["name"] as String? ?? "",
      image: json["image"] as String? ?? "",
      banner: json["banner"] as String? ?? "",
      isFeatured: json["isFeatured"] as bool? ?? false,
      parentId: json["parentId"] as String? ?? "",
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    String? image,
    String? banner,
    bool? isFeatured,
    String? parentId,
    DateTime? createdAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      banner: banner ?? this.banner,
      isFeatured: isFeatured ?? this.isFeatured,
      parentId: parentId ?? this.parentId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
