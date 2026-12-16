import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:yas_martix/core/constants/cloudinary_config.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// The Media library: upload, list, remove.
abstract class MediaRepository {
  /// False until the Cloudinary values are given to the build.
  bool get canUpload;

  Future<List<MediaModel>> fetchAll();

  Future<MediaModel> upload({
    required Uint8List bytes,
    required String name,
    required MediaFolder folder,
  });

  /// Removes it from the library. The file stays on Cloudinary: deleting
  /// there needs the API secret, which must never be in the app.
  Future<void> remove(MediaModel item);

  /// Checks a file before it is sent; null when it is fine.
  static String? problemWith(String name, int bytes) {
    final ext = name.split(".").last.toLowerCase();
    if (!CloudinaryConfig.allowedExtensions.contains(ext)) {
      return '"$name" is not a JPG, PNG or WebP picture.';
    }
    if (bytes > CloudinaryConfig.maxBytes) {
      return '"$name" is larger than 5 MB.';
    }
    return null;
  }
}

class CloudinaryMediaRepository implements MediaRepository {
  final FirebaseFirestore _db;
  final http.Client _http;

  CloudinaryMediaRepository({FirebaseFirestore? db, http.Client? client})
    : _db = db ?? FirebaseFirestore.instance,
      _http = client ?? http.Client();

  CollectionReference<Map<String, dynamic>> get _media =>
      _db.collection("media");

  @override
  bool get canUpload => CloudinaryConfig.isConfigured;

  @override
  Future<List<MediaModel>> fetchAll() async {
    try {
      final snapshot = await _media
          .orderBy("createdAt", descending: true)
          .get();
      return [
        for (final doc in snapshot.docs)
          MediaModel.fromJson(doc.id, doc.data()),
      ];
    } catch (error) {
      throw AppException.from(error);
    }
  }

  @override
  Future<MediaModel> upload({
    required Uint8List bytes,
    required String name,
    required MediaFolder folder,
  }) async {
    if (!canUpload) {
      throw const AppException("Cloudinary is not set up for this build.");
    }
    final problem = MediaRepository.problemWith(name, bytes.length);
    if (problem != null) throw AppException(problem);
    try {
      final request =
          http.MultipartRequest(
              "POST",
              Uri.https(
                "api.cloudinary.com",
                "/v1_1/${CloudinaryConfig.cloudName}/image/upload",
              ),
            )
            ..fields["upload_preset"] = CloudinaryConfig.uploadPreset
            ..fields["folder"] = "yas-martix/${folder.name}"
            ..files.add(
              http.MultipartFile.fromBytes("file", bytes, filename: name),
            );
      final response = await http.Response.fromStream(
        await _http.send(request),
      );
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        final message =
            (body["error"] as Map<String, dynamic>?)?["message"] as String?;
        throw AppException(
          message ?? "Upload failed (${response.statusCode}).",
        );
      }
      final item = MediaModel(
        url: body["secure_url"] as String,
        folder: folder,
        name: name,
        bytes: (body["bytes"] as num? ?? bytes.length).toInt(),
        width: (body["width"] as num? ?? 0).toInt(),
        height: (body["height"] as num? ?? 0).toInt(),
      );
      final ref = await _media.add({
        ...item.toJson(),
        "createdAt": FieldValue.serverTimestamp(),
      });
      return item.copyWith(id: ref.id, createdAt: DateTime.now());
    } on AppException {
      rethrow;
    } catch (error) {
      throw AppException.from(error);
    }
  }

  @override
  Future<void> remove(MediaModel item) async {
    try {
      await _media.doc(item.id).delete();
    } catch (error) {
      throw AppException.from(error);
    }
  }
}
