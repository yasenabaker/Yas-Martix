class UserModel {
  final String firstName;
  final String lastName;
  final String userName;
  final String email;
  final String phoneNumber;
  final String image;

  const UserModel({
    required this.firstName,
    required this.lastName,
    required this.userName,
    required this.email,
    required this.phoneNumber,
    required this.image,
  });

  String get fullName => "$firstName $lastName";

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? userName,
    String? email,
    String? phoneNumber,
  }) {
    return UserModel(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      image: image,
    );
  }
}
