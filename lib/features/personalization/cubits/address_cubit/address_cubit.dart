import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/data/repositories/address/address_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';
import 'package:yas_martix/core/utils/network/network_info.dart';

part 'address_state.dart';

/// The signed-in user's delivery addresses, stored in Firestore.
class AddressCubit extends Cubit<AddressState> {
  final AddressRepository _repository;
  final NetworkInfo _network;
  String? _uid;

  AddressCubit({
    required AddressRepository repository,
    required NetworkInfo networkInfo,
  }) : _repository = repository,
       _network = networkInfo,
       super(const AddressState());

  Future<void> attachUser(String uid) async {
    if (_uid == uid) return;
    _uid = uid;
    emit(const AddressState(isLoading: true));
    try {
      final result = await _repository.fetch(uid);
      if (_uid != uid) return;
      emit(
        AddressState(
          addresses: result.addresses,
          selectedId: result.selectedId ?? _firstId(result.addresses),
        ),
      );
    } catch (error) {
      if (_uid == uid) {
        emit(AddressState(errorMessage: AppException.from(error).message));
      }
    }
  }

  void detachUser() {
    _uid = null;
    emit(const AddressState());
  }

  /// Runs a change with the internet check; returns true on success.
  Future<bool> _change(Future<void> Function(String uid) action) async {
    final uid = _uid;
    if (uid == null) return false;
    emit(state.copyWith(isLoading: true));
    try {
      if (!await _network.isConnected()) throw AppException.noInternet;
      await action(uid);
      return true;
    } catch (error) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: AppException.from(error).message,
        ),
      );
      return false;
    }
  }

  /// The selection shows at once; the server is updated in the background
  /// and the old choice comes back if that fails.
  Future<void> selectAddress(String id) async {
    final previous = state.selectedId;
    if (previous == id) return;
    emit(state.copyWith(selectedId: id));
    final ok = await _change((uid) => _repository.select(uid, id));
    emit(
      ok
          ? state.copyWith(isLoading: false)
          : state.copyWith(
              selectedId: previous,
              errorMessage: state.errorMessage,
            ),
    );
  }

  /// A newly added address becomes the selected one. Returns true when saved.
  Future<bool> addAddress({
    required String name,
    required String phoneNumber,
    required String street,
    required String postalCode,
    required String city,
    required String state,
    required String country,
  }) {
    final address = AddressModel(
      name: name.trim(),
      phoneNumber: phoneNumber.trim(),
      street: street.trim(),
      postalCode: postalCode.trim(),
      city: city.trim(),
      state: state.trim(),
      country: country.trim(),
    );
    return _change((uid) async {
      final saved = await _repository.add(uid, address);
      emit(
        AddressState(
          addresses: [...this.state.addresses, saved],
          selectedId: saved.id,
        ),
      );
    });
  }

  Future<bool> deleteAddress(String id) => _change((uid) async {
    await _repository.delete(uid, id);
    final addresses = state.addresses.where((a) => a.id != id).toList();
    final wasSelected = state.selectedId == id;
    final selectedId = wasSelected ? _firstId(addresses) : state.selectedId;
    if (wasSelected && selectedId != null) {
      await _repository.select(uid, selectedId);
    }
    emit(AddressState(addresses: addresses, selectedId: selectedId));
  });

  static String? _firstId(List<AddressModel> addresses) =>
      addresses.isEmpty ? null : addresses.first.id;
}
