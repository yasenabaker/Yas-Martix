import 'package:cloud_firestore/cloud_firestore.dart';

/// The Media library's folders (course video 92), one per kind of picture.
enum MediaFolder {
  products("Products"),
  categories("Categories"),
  brands("Brands"),
  banners("Banners"),
  users("Users"),
  app("App");

  final String label;
  const MediaFolder(this.label);

  static MediaFolder parse(String? name) => MediaFolder.values.firstWhere(
    (f) => f.name == name,
    orElse: () => MediaFolder.products,
  );
}

/// An uploaded picture: the file is on Cloudinary, the record in
/// Firestore `media/{id}` so the panel can list and reuse it.
class MediaModel {
  final String id;
  final String url;
  final MediaFolder folder;
  final String name;
  final int bytes;
  final int width;
  final int height;
  final DateTime? createdAt;

  const MediaModel({
    this.id = "",
    required this.url,
    required this.folder,
    required this.name,
    this.bytes = 0,
    this.width = 0,
    this.height = 0,
    this.createdAt,
  });

  String get sizeLabel => bytes >= 1 << 20
      ? "${(bytes / (1 << 20)).toStringAsFixed(1)} MB"
      : "${(bytes / 1024).round()} KB";

  Map<String, dynamic> toJson() => {
    "url": url,
    "folder": folder.name,
    "name": name,
    "bytes": bytes,
    "width": width,
    "height": height,
  };

  factory MediaModel.fromJson(String id, Map<String, dynamic> json) {
    final created = json["createdAt"];
    return MediaModel(
      id: id,
      url: json["url"] as String? ?? "",
      folder: MediaFolder.parse(json["folder"] as String?),
      name: json["name"] as String? ?? "",
      bytes: (json["bytes"] as num? ?? 0).toInt(),
      width: (json["width"] as num? ?? 0).toInt(),
      height: (json["height"] as num? ?? 0).toInt(),
      createdAt: switch (created) {
        Timestamp t => t.toDate(),
        DateTime d => d,
        _ => null,
      },
    );
  }

  MediaModel copyWith({String? id, DateTime? createdAt}) => MediaModel(
    id: id ?? this.id,
    url: url,
    folder: folder,
    name: name,
    bytes: bytes,
    width: width,
    height: height,
    createdAt: createdAt ?? this.createdAt,
  );
}
