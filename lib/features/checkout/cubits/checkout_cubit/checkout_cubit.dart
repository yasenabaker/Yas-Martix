import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/repositories/coupon/coupon_repository.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

part 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final CouponRepository _coupons;

  /// The course's demo codes were written in the app; now the admin
  /// creates codes on the Coupons page and the app looks them up.
  CheckoutCubit({required CouponRepository couponRepository})
    : _coupons = couponRepository,
      super(const CheckoutState());

  void selectPaymentMethod(PaymentMethod method) {
    emit(state.copyWith(paymentMethod: method));
  }

  Future<void> applyCoupon(String code, {required double subtotal}) async {
    emit(state.copyWith(isCheckingCoupon: true, couponMessage: ""));
    try {
      final coupon = await _coupons.find(code);
      final problem = coupon == null
          ? "This code is not valid"
          : coupon.problemFor(subtotal, DateTime.now());
      if (problem != null) {
        emit(
          CheckoutState(
            paymentMethod: state.paymentMethod,
            couponMessage: problem,
          ),
        );
      } else {
        emit(
          CheckoutState(
            paymentMethod: state.paymentMethod,
            coupon: coupon,
            couponMessage: "${coupon!.label} applied",
          ),
        );
      }
    } catch (error) {
      emit(
        CheckoutState(
          paymentMethod: state.paymentMethod,
          couponMessage: AppException.from(error).message,
        ),
      );
    }
  }

  void removeCoupon() =>
      emit(CheckoutState(paymentMethod: state.paymentMethod));

  void reset() => emit(const CheckoutState());
}
