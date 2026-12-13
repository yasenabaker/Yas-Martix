import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/cart_item_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/order/cubits/order_cubit/order_cubit.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';
import 'package:yas_martix/features/wishlist/cubits/wishlist_cubit/wishlist_cubit.dart';

void main() {
  group("CheckoutCubit", () {
    test("valid coupon gives the discount", () {
      final cubit = CheckoutCubit()..applyCoupon(" yas10 ");
      final summary = cubit.state.summary(200, "EG");

      expect(cubit.state.hasCoupon, isTrue);
      expect(summary.discount, 20);
      // 200 + 5 shipping + 20 tax (10%) - 20 discount
      expect(summary.total, 205);
    });

    test("invalid coupon gives no discount and a message", () {
      final cubit = CheckoutCubit()..applyCoupon("NOPE");

      expect(cubit.state.hasCoupon, isFalse);
      expect(cubit.state.couponMessage, isNotEmpty);
      expect(cubit.state.summary(100, "EG").discount, 0);
    });

    test("empty cart has no shipping fee", () {
      expect(CheckoutCubit().state.summary(0, "EG").total, 0);
    });

    test("payment method can be changed", () {
      final cubit = CheckoutCubit()..selectPaymentMethod(PaymentMethod.visa);
      expect(cubit.state.paymentMethod, PaymentMethod.visa);
    });
  });

  group("OrderCubit", () {
    test("placed order is stored first with the checkout totals", () {
      final address = AddressCubit().state.selectedAddress!;
      final item = CartItemModel(
        product: const ProductModel(
          id: "p",
          title: "Shoe",
          brandId: "b",
          categoryIds: ["c"],
          price: 100,
          stock: 3,
          images: ["image.png"],
        ),
        quantity: 2,
      );
      final summary = CheckoutCubit().state.summary(200, "EG");
      final cubit = OrderCubit();

      final first = cubit.placeOrder(
        items: [item],
        address: address,
        paymentMethod: PaymentMethod.payPal,
        summary: summary,
      );
      final second = cubit.placeOrder(
        items: [item],
        address: address,
        paymentMethod: PaymentMethod.visa,
        summary: summary,
      );

      expect(cubit.state.orders.first.id, second.id);
      expect(first.id, isNot(second.id));
      expect(first.total, summary.total);
      expect(first.itemsCount, 2);
      expect(first.status, OrderStatus.processing);
    });
  });

  group("AddressCubit", () {
    test("a new address becomes the selected one", () {
      final cubit = AddressCubit();
      final before = cubit.state.addresses.length;
      cubit.addAddress(
        name: "Test",
        phoneNumber: "0100",
        street: "Street",
        postalCode: "123",
        city: "Giza",
        state: "Giza",
        country: "Egypt",
      );

      expect(cubit.state.addresses.length, before + 1);
      expect(cubit.state.selectedAddress!.city, "Giza");
    });

    test("deleting the selected address selects another one", () {
      final cubit = AddressCubit();
      final selected = cubit.state.selectedId!;
      cubit.deleteAddress(selected);

      expect(cubit.state.selectedId, isNot(selected));
      expect(cubit.state.selectedAddress, isNotNull);
    });
  });

  group("WishlistCubit", () {
    test("toggle adds then removes", () {
      final cubit = WishlistCubit()..toggleFavorite("p1");
      expect(cubit.state.isFavorite("p1"), isTrue);
      cubit.toggleFavorite("p1");
      expect(cubit.state.isFavorite("p1"), isFalse);
    });
  });
}
