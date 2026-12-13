import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/image_strings.dart';

/// Display name and logo for each [PaymentMethod].
extension PaymentMethodExtension on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.payPal => "PayPal",
    PaymentMethod.googlePay => "Google Pay",
    PaymentMethod.visa => "Visa",
    PaymentMethod.applePay => "Apple Pay",
    PaymentMethod.masterCard => "Mastercard",
    PaymentMethod.creditCard => "Credit Card",
  };

  String get image => switch (this) {
    PaymentMethod.payPal => YImageStrings.paypal,
    PaymentMethod.googlePay => YImageStrings.googlePay,
    PaymentMethod.visa => YImageStrings.visa,
    PaymentMethod.applePay => YImageStrings.applePay,
    PaymentMethod.masterCard => YImageStrings.masterCard,
    PaymentMethod.creditCard => YImageStrings.creditCard,
  };
}
