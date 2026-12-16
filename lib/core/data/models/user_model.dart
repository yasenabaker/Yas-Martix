import 'package:yas_martix/core/constants/image_strings.dart';

/// A customer's profile, stored in Firestore at `users/{id}`.
///
/// The `role` field (admin) is never part of this model: only the
/// Firebase console or an admin can set it, and the security rules
/// reject any client write that touches it.
class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String userName;
  final String email;
  final String phoneNumber;

  /// The uploaded profile picture (a Cloudinary link, `profilePicture`
  /// in Firestore), or the bundled default.
  final String image;

  const UserModel({
    this.id = "",
    required this.firstName,
    required this.lastName,
    required this.userName,
    required this.email,
    required this.phoneNumber,
    this.image = YImageStrings.user,
  });

  static const UserModel empty = UserModel(
    firstName: "",
    lastName: "",
    userName: "",
    email: "",
    phoneNumber: "",
  );

  String get fullName => "$firstName $lastName".trim();

  Map<String, dynamic> toJson() => {
    "firstName": firstName,
    "lastName": lastName,
    "userName": userName,
    "email": email,
    "phoneNumber": phoneNumber,
  };

  /// Missing fields become empty strings instead of crashing the app.
  factory UserModel.fromJson(String id, Map<String, dynamic> json) {
    String read(String key) => (json[key] as String?)?.trim() ?? "";
    return UserModel(
      id: id,
      firstName: read("firstName"),
      lastName: read("lastName"),
      userName: read("userName"),
      email: read("email"),
      phoneNumber: read("phoneNumber"),
      image:
          isPictureUrl(read("profilePicture")) ||
              isDemoAvatar(read("profilePicture"))
          ? read("profilePicture")
          : YImageStrings.user,
    );
  }

  /// Only https links to Cloudinary are shown (the rules check the same).
  static bool isPictureUrl(String url) =>
      url.length <= 500 &&
      RegExp(
        r"^https://res\.cloudinary\.com/[a-z0-9_-]+/image/upload/",
      ).hasMatch(url);

  /// The illustrated avatars bundled for demo customers.
  static bool isDemoAvatar(String path) => RegExp(
    r"^assets/images/user/avatars/avatar_[0-9]{2}\.png$",
  ).hasMatch(path);

  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? userName,
    String? email,
    String? phoneNumber,
    String? image,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      image: image ?? this.image,
    );
  }
}
