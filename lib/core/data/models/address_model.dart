/// A delivery address, stored at `users/{uid}/addresses/{id}`.
class AddressModel {
  final String id;
  final String name;
  final String phoneNumber;
  final String street;
  final String postalCode;
  final String city;
  final String state;
  final String country;

  const AddressModel({
    this.id = "",
    required this.name,
    required this.phoneNumber,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.state,
    required this.country,
  });

  String get fullAddress => "$street, $city, $state $postalCode, $country";

  Map<String, dynamic> toJson() => {
    "name": name,
    "phoneNumber": phoneNumber,
    "street": street,
    "postalCode": postalCode,
    "city": city,
    "state": state,
    "country": country,
  };

  factory AddressModel.fromJson(String id, Map<String, dynamic> json) {
    String read(String key) => (json[key] as String?) ?? "";
    return AddressModel(
      id: id,
      name: read("name"),
      phoneNumber: read("phoneNumber"),
      street: read("street"),
      postalCode: read("postalCode"),
      city: read("city"),
      state: read("state"),
      country: read("country"),
    );
  }

  AddressModel copyWith({String? id}) => AddressModel(
    id: id ?? this.id,
    name: name,
    phoneNumber: phoneNumber,
    street: street,
    postalCode: postalCode,
    city: city,
    state: state,
    country: country,
  );
}
