part of 'checkout_cubit.dart';

class CheckoutState {
  final PaymentMethod paymentMethod;

  /// The applied promo code, or null.
  final CouponModel? coupon;
  final bool isCheckingCoupon;

  /// Feedback shown under the coupon field; empty when there is nothing to say.
  final String couponMessage;

  const CheckoutState({
    this.paymentMethod = PaymentMethod.payPal,
    this.coupon,
    this.isCheckingCoupon = false,
    this.couponMessage = "",
  });

  bool get hasCoupon => coupon != null;
  String get couponCode => coupon?.code ?? "";

  /// All the money shown on the checkout screen comes from here,
  /// so the numbers on the screen and in the saved order always match.
  /// The discount drops to 0 if the cart falls below the code's minimum.
  CheckoutSummary summary(double subtotal, String location) {
    final shipping = subtotal == 0
        ? 0.0
        : YPricingCalculator.getShippingCost(location);
    final tax = subtotal * YPricingCalculator.getTaxRateForLocation(location);
    final discount = coupon?.discountFor(subtotal, DateTime.now()) ?? 0;
    return CheckoutSummary(
      subtotal: subtotal,
      shippingFee: shipping,
      taxFee: tax,
      discount: discount,
      couponCode: discount > 0 ? couponCode : "",
    );
  }

  CheckoutState copyWith({
    PaymentMethod? paymentMethod,
    bool? isCheckingCoupon,
    String? couponMessage,
  }) {
    return CheckoutState(
      paymentMethod: paymentMethod ?? this.paymentMethod,
      coupon: coupon,
      isCheckingCoupon: isCheckingCoupon ?? false,
      couponMessage: couponMessage ?? this.couponMessage,
    );
  }
}

class CheckoutSummary {
  final double subtotal;
  final double shippingFee;
  final double taxFee;
  final double discount;
  final String couponCode;

  const CheckoutSummary({
    required this.subtotal,
    required this.shippingFee,
    required this.taxFee,
    required this.discount,
    this.couponCode = "",
  });

  double get total => subtotal + shippingFee + taxFee - discount;
}
