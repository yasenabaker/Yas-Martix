import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/repositories/address/address_repository.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

typedef CustomerDetailsArgs = ({
  CustomerRecord customer,
  List<OrderModel> orders,
});

class CustomerDetailsState {
  final bool isLoading;
  final List<AddressModel> addresses;
  final String? selectedAddressId;
  final String errorMessage;

  const CustomerDetailsState({
    this.isLoading = true,
    this.addresses = const [],
    this.selectedAddressId,
    this.errorMessage = "",
  });
}

/// One customer (course video 109): profile, addresses and orders.
class CustomerDetailsCubit extends Cubit<CustomerDetailsState> {
  final AddressRepository _addresses;
  final CustomerRecord customer;
  final List<OrderModel> orders;

  CustomerDetailsCubit({
    required AddressRepository addressRepository,
    required this.customer,
    required this.orders,
  }) : _addresses = addressRepository,
       super(const CustomerDetailsState());

  Future<void> load() async {
    try {
      final result = await _addresses.fetch(customer.user.id);
      emit(
        CustomerDetailsState(
          isLoading: false,
          addresses: result.addresses,
          selectedAddressId: result.selectedId,
        ),
      );
    } catch (error) {
      emit(
        CustomerDetailsState(
          isLoading: false,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }
}
