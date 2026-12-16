import 'package:cloud_firestore/cloud_firestore.dart';

class BrandModel {
  final String id;
  final String name;
  final String image;
  final bool isFeatured;

  /// Categories the brand sells in. Kept on the brand document itself
  /// (the course uses a separate BrandCategory collection, one more read
  /// per brand); also lets the app query brands by category.
  final List<String> categoryIds;

  /// Set by the server when the admin creates it; null for older data.
  final DateTime? createdAt;

  const BrandModel({
    required this.id,
    required this.name,
    required this.image,
    this.isFeatured = false,
    this.categoryIds = const [],
    this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "image": image,
    "isFeatured": isFeatured,
    "categoryIds": categoryIds,
  };

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    final created = json["createdAt"];
    return BrandModel(
      id: json["id"] as String,
      name: json["name"] as String? ?? "",
      image: json["image"] as String? ?? "",
      isFeatured: json["isFeatured"] as bool? ?? false,
      categoryIds: [
        for (final id in json["categoryIds"] as List? ?? const []) id as String,
      ],
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  BrandModel copyWith({
    String? id,
    String? name,
    String? image,
    bool? isFeatured,
    List<String>? categoryIds,
    DateTime? createdAt,
  }) {
    return BrandModel(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      isFeatured: isFeatured ?? this.isFeatured,
      categoryIds: categoryIds ?? this.categoryIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
