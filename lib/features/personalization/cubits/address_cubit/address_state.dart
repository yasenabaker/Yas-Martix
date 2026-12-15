part of 'address_cubit.dart';

class AddressState {
  final List<AddressModel> addresses;
  final String? selectedId;
  final bool isLoading;

  /// The last error, ready to show; empty when there is none.
  final String errorMessage;

  const AddressState({
    this.addresses = const [],
    this.selectedId,
    this.isLoading = false,
    this.errorMessage = "",
  });

  AddressModel? get selectedAddress {
    for (final address in addresses) {
      if (address.id == selectedId) return address;
    }
    return null;
  }

  AddressState copyWith({
    List<AddressModel>? addresses,
    String? selectedId,
    bool clearSelection = false,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AddressState(
      addresses: addresses ?? this.addresses,
      selectedId: clearSelection ? null : selectedId ?? this.selectedId,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? "",
    );
  }
}
