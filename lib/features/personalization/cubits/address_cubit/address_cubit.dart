import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/address_model.dart';

part 'address_state.dart';

class AddressCubit extends Cubit<AddressState> {
  AddressCubit()
    : super(
        AddressState(
          addresses: _sampleAddresses,
          selectedId: _sampleAddresses.first.id,
        ),
      );

  void selectAddress(String id) {
    emit(AddressState(addresses: state.addresses, selectedId: id));
  }

  /// A newly added address becomes the selected one.
  void addAddress({
    required String name,
    required String phoneNumber,
    required String street,
    required String postalCode,
    required String city,
    required String state,
    required String country,
  }) {
    final address = AddressModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      phoneNumber: phoneNumber.trim(),
      street: street.trim(),
      postalCode: postalCode.trim(),
      city: city.trim(),
      state: state.trim(),
      country: country.trim(),
    );
    emit(
      AddressState(
        addresses: [...this.state.addresses, address],
        selectedId: address.id,
      ),
    );
  }

  void deleteAddress(String id) {
    final addresses = state.addresses.where((a) => a.id != id).toList();
    final selectedId = state.selectedId == id
        ? (addresses.isEmpty ? null : addresses.first.id)
        : state.selectedId;
    emit(AddressState(addresses: addresses, selectedId: selectedId));
  }
}

/// Demo data so the address and checkout screens are not empty on first run.
const List<AddressModel> _sampleAddresses = [
  AddressModel(
    id: "a1",
    name: "Yassin Abaker",
    phoneNumber: "01012345678",
    street: "12 Tahrir Street",
    postalCode: "11511",
    city: "Cairo",
    state: "Cairo",
    country: "Egypt",
  ),
  AddressModel(
    id: "a2",
    name: "Yassin Abaker",
    phoneNumber: "01098765432",
    street: "45 Corniche Road",
    postalCode: "21500",
    city: "Alexandria",
    state: "Alexandria",
    country: "Egypt",
  ),
];
