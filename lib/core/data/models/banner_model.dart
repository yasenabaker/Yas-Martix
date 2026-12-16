import 'package:cloud_firestore/cloud_firestore.dart';

/// A home-screen banner (course videos 110-111): a picture, where a tap
/// leads, and whether it is shown.
class BannerModel {
  final String id;
  final String image;

  /// One of [BannerTargets] keys: "" (no link), "all-products",
  /// "all-brands", "search", "cart", `brand:<id>` or `category:<id>`.
  final String target;
  final bool active;
  final DateTime? createdAt;

  const BannerModel({
    this.id = "",
    required this.image,
    this.target = "",
    this.active = true,
    this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    "image": image,
    "target": target,
    "active": active,
  };

  factory BannerModel.fromJson(String id, Map<String, dynamic> json) {
    final created = json["createdAt"];
    return BannerModel(
      id: id,
      image: json["image"] as String? ?? "",
      target: json["target"] as String? ?? "",
      active: json["active"] as bool? ?? true,
      createdAt: switch (created) {
        Timestamp t => t.toDate(),
        DateTime d => d,
        _ => null,
      },
    );
  }

  BannerModel copyWith({
    String? id,
    String? image,
    String? target,
    bool? active,
    DateTime? createdAt,
  }) => BannerModel(
    id: id ?? this.id,
    image: image ?? this.image,
    target: target ?? this.target,
    active: active ?? this.active,
    createdAt: createdAt ?? this.createdAt,
  );
}

/// The places a banner can open, by name (the course lists app routes).
class BannerTargets {
  BannerTargets._();

  static const Map<String, String> fixed = {
    "": "No link",
    "all-products": "All products",
    "all-brands": "All brands",
    "search": "Search",
    "cart": "Cart",
  };
}
