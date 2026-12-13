import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/helpers/pricing_calculator.dart';

part 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit() : super(const CheckoutState());

  /// Demo coupons: code -> discount rate.
  static const Map<String, double> _coupons = {
    "YAS10": 0.10,
    "WELCOME20": 0.20,
  };

  void selectPaymentMethod(PaymentMethod method) {
    emit(state.copyWith(paymentMethod: method));
  }

  void applyCoupon(String code) {
    final normalized = code.trim().toUpperCase();
    final rate = _coupons[normalized];
    if (rate == null) {
      emit(
        state.copyWith(
          couponCode: "",
          discountRate: 0,
          couponMessage: "This code is not valid",
        ),
      );
    } else {
      emit(
        state.copyWith(
          couponCode: normalized,
          discountRate: rate,
          couponMessage: "${(rate * 100).round()}% discount applied",
        ),
      );
    }
  }

  void removeCoupon() =>
      emit(state.copyWith(couponCode: "", discountRate: 0, couponMessage: ""));

  void reset() => emit(const CheckoutState());
}
