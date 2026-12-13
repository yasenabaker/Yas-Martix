part of 'address_cubit.dart';

class AddressState {
  final List<AddressModel> addresses;
  final String? selectedId;

  const AddressState({this.addresses = const [], this.selectedId});

  AddressModel? get selectedAddress {
    for (final address in addresses) {
      if (address.id == selectedId) return address;
    }
    return null;
  }
}
