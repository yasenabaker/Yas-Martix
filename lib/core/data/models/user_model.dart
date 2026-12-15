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

  /// A bundled asset path until profile photos are uploaded.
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
    );
  }

  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? userName,
    String? email,
    String? phoneNumber,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      image: image,
    );
  }
}
