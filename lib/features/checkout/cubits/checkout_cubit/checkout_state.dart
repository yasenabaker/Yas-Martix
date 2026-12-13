part of 'checkout_cubit.dart';

class CheckoutState {
  final PaymentMethod paymentMethod;
  final String couponCode;
  final double discountRate;

  /// Feedback shown under the coupon field; empty when there is nothing to say.
  final String couponMessage;

  const CheckoutState({
    this.paymentMethod = PaymentMethod.payPal,
    this.couponCode = "",
    this.discountRate = 0,
    this.couponMessage = "",
  });

  bool get hasCoupon => couponCode.isNotEmpty;

  /// All the money shown on the checkout screen comes from here,
  /// so the numbers on the screen and in the saved order always match.
  CheckoutSummary summary(double subtotal, String location) {
    final shipping = subtotal == 0
        ? 0.0
        : YPricingCalculator.getShippingCost(location);
    final tax = subtotal * YPricingCalculator.getTaxRateForLocation(location);
    final discount = subtotal * discountRate;
    return CheckoutSummary(
      subtotal: subtotal,
      shippingFee: shipping,
      taxFee: tax,
      discount: discount,
    );
  }

  CheckoutState copyWith({
    PaymentMethod? paymentMethod,
    String? couponCode,
    double? discountRate,
    String? couponMessage,
  }) {
    return CheckoutState(
      paymentMethod: paymentMethod ?? this.paymentMethod,
      couponCode: couponCode ?? this.couponCode,
      discountRate: discountRate ?? this.discountRate,
      couponMessage: couponMessage ?? this.couponMessage,
    );
  }
}

class CheckoutSummary {
  final double subtotal;
  final double shippingFee;
  final double taxFee;
  final double discount;

  const CheckoutSummary({
    required this.subtotal,
    required this.shippingFee,
    required this.taxFee,
    required this.discount,
  });

  double get total => subtotal + shippingFee + taxFee - discount;
}
