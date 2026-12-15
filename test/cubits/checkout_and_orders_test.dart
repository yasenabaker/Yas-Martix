import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/cart_item_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/order/cubits/order_cubit/order_cubit.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';
import 'package:yas_martix/features/wishlist/cubits/wishlist_cubit/wishlist_cubit.dart';

import '../helpers/fake_backend.dart';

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

    test("placed order is saved first, pending, with the checkout totals "
        "and a copy of the product", () async {
      final repo = FakeOrderRepository();
      final cubit = OrderCubit(
        repository: repo,
        networkInfo: FakeNetworkInfo(),
      );
      await cubit.attachUser("u1");

      final first = (await cubit.placeOrder(
        items: [item],
        address: demoAddresses.first,
        paymentMethod: PaymentMethod.payPal,
        summary: summary,
      ))!;
      final second = (await cubit.placeOrder(
        items: [item],
        address: demoAddresses.first,
        paymentMethod: PaymentMethod.visa,
        summary: summary,
      ))!;

      expect(cubit.state.orders.first.id, second.id);
      expect(first.id, isNot(second.id));
      expect(first.userId, "u1");
      expect(first.total, summary.total);
      expect(first.itemsCount, 2);
      expect(first.status, OrderStatus.pending);
      expect(first.items.single.unitPrice, 100);
      expect(first.number, startsWith("#"));
      expect(repo.orders.length, 2);
    });

    test(
      "no order without a user, without internet, or on a server error",
      () async {
        final repo = FakeOrderRepository();
        final network = FakeNetworkInfo();
        final cubit = OrderCubit(repository: repo, networkInfo: network);
        Future<OrderModel?> place() => cubit.placeOrder(
          items: [item],
          address: demoAddresses.first,
          paymentMethod: PaymentMethod.visa,
          summary: summary,
        );

        expect(await place(), isNull, reason: "signed out");

        await cubit.attachUser("u1");
        network.connected = false;
        expect(await place(), isNull);
        expect(cubit.state.errorMessage, contains("internet"));

        network.connected = true;
        repo.fail = true;
        expect(await place(), isNull);
        expect(cubit.state.isLoading, isFalse);
        expect(repo.orders, isEmpty);
      },
    );

    test("each user loads only their own orders", () async {
      final repo = FakeOrderRepository();
      final cubit = OrderCubit(
        repository: repo,
        networkInfo: FakeNetworkInfo(),
      );
      await cubit.attachUser("alice");
      await cubit.placeOrder(
        items: [item],
        address: demoAddresses.first,
        paymentMethod: PaymentMethod.visa,
        summary: summary,
      );
      cubit.detachUser();
      await cubit.attachUser("bob");
      expect(cubit.state.orders, isEmpty);
    });
  });

  group("AddressCubit", () {
    Future<AddressCubit> signedIn(FakeAddressRepository repo) async {
      final cubit = AddressCubit(
        repository: repo,
        networkInfo: FakeNetworkInfo(),
      );
      await cubit.attachUser(demoUser.id);
      return cubit;
    }

    test("loads the user's addresses and the selected one", () async {
      final cubit = await signedIn(FakeAddressRepository());
      expect(cubit.state.addresses.length, 2);
      expect(cubit.state.selectedAddress!.city, "Cairo");
    });

    test("a new address is saved and becomes the selected one", () async {
      final repo = FakeAddressRepository();
      final cubit = await signedIn(repo);
      final ok = await cubit.addAddress(
        name: " Test ",
        phoneNumber: "0100",
        street: "Street",
        postalCode: "123",
        city: "Giza",
        state: "Giza",
        country: "Egypt",
      );

      expect(ok, isTrue);
      expect(cubit.state.addresses.length, 3);
      expect(cubit.state.selectedAddress!.city, "Giza");
      expect(cubit.state.selectedAddress!.name, "Test");
      expect(repo.byUser[demoUser.id]!.length, 3);
    });

    test("deleting the selected address selects another one", () async {
      final repo = FakeAddressRepository();
      final cubit = await signedIn(repo);
      final selected = cubit.state.selectedId!;
      await cubit.deleteAddress(selected);

      expect(cubit.state.selectedId, isNot(selected));
      expect(cubit.state.selectedAddress, isNotNull);
      expect(repo.selected[demoUser.id], cubit.state.selectedId);
    });

    test("a failed selection goes back to the previous one", () async {
      final repo = FakeAddressRepository();
      final cubit = await signedIn(repo);
      repo.fail = true;
      await cubit.selectAddress("a2");

      expect(cubit.state.selectedId, "a1");
      expect(cubit.state.errorMessage, isNotEmpty);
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
