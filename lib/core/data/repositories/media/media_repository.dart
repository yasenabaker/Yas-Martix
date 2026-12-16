import 'dart:convert';
import 'dart:math';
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

  /// Pictures are read in pages (course video 95: fewer Firestore reads).
  static const int pageSize = 20;

  /// The next [pageSize] pictures of [folder], newest first, after the
  /// picture with id [afterId] (the first page when null).
  Future<List<MediaModel>> fetchPage(MediaFolder folder, {String? afterId});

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

  /// Ids sort newest first (the time counted down, then a random tail),
  /// so a page is `orderBy(documentId)` and needs no composite index.
  static String newId(DateTime at) {
    final countdown = (9999999999999 - at.millisecondsSinceEpoch)
        .toString()
        .padLeft(13, "0");
    final tail = Random.secure().nextInt(1 << 32).toRadixString(36);
    return "$countdown-$tail";
  }

  @override
  Future<List<MediaModel>> fetchPage(
    MediaFolder folder, {
    String? afterId,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _media.where(
        "folder",
        isEqualTo: folder.name,
      );
      // "After this id" as a range on the id itself: the same result as
      // startAfter, and it works in the emulator and in tests too.
      if (afterId != null) {
        query = query.where(FieldPath.documentId, isGreaterThan: afterId);
      }
      query = query
          .orderBy(FieldPath.documentId)
          .limit(MediaRepository.pageSize);
      final snapshot = await query.get();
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
      final id = newId(DateTime.now());
      await _media.doc(id).set({
        ...item.toJson(),
        "createdAt": FieldValue.serverTimestamp(),
      });
      return item.copyWith(id: id, createdAt: DateTime.now());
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
