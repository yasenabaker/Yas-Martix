import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/wishlist/cubits/wishlist_cubit/wishlist_cubit.dart';

ProductModel _product(String id, {int stock = 5}) => ProductModel(
  id: id,
  title: "Product $id",
  brandId: "b",
  categoryIds: const ["c"],
  price: 100,
  stock: stock,
  images: const ["image.png"],
);

void main() {
  final storage = AppLocalStorage();
  final catalog = [_product("p1"), _product("p2", stock: 2)];

  group("cart", () {
    test("each user keeps their own cart", () async {
      final cart = CartCubit(storage: storage);
      await cart.attachUser("alice", catalog);
      cart.addToCart(catalog[0], color: "Red", quantity: 2);

      cart.detachUser();
      expect(cart.state.isEmpty, isTrue, reason: "signed out");

      await cart.attachUser("bob", catalog);
      expect(cart.state.isEmpty, isTrue, reason: "bob never sees alice's");

      cart.detachUser();
      await cart.attachUser("alice", catalog);
      expect(cart.state.items.single.quantity, 2);
      expect(cart.state.items.single.color, "Red");
      await cart.close();
    });

    test(
      "restoring drops removed products and caps to current stock",
      () async {
        final first = CartCubit(storage: storage);
        await first.attachUser("carol", catalog);
        first.addToCart(catalog[0]);
        first.addToCart(catalog[1], quantity: 2);
        await first.close();

        // Later: p1 was deleted and p2 has only 1 left.
        final second = CartCubit(storage: storage);
        await second.attachUser("carol", [_product("p2", stock: 1)]);

        expect(second.state.items.single.product.id, "p2");
        expect(second.state.items.single.quantity, 1);
        await second.close();
      },
    );

    test("without a user nothing is saved", () async {
      final cart = CartCubit(storage: storage)..addToCart(catalog[0]);
      await cart.attachUser("dave", catalog);
      expect(cart.state.isEmpty, isTrue);
      await cart.close();
    });
  });

  group("wishlist", () {
    test("each user keeps their own favourites", () async {
      final wishlist = WishlistCubit(storage: storage);
      await wishlist.attachUser("alice");
      wishlist.toggleFavorite("p1");

      wishlist.detachUser();
      await wishlist.attachUser("bob");
      expect(wishlist.state.productIds, isEmpty);

      wishlist.detachUser();
      await wishlist.attachUser("alice");
      expect(wishlist.state.isFavorite("p1"), isTrue);
      await wishlist.close();
    });

    test("favourites of deleted products are removed", () async {
      final wishlist = WishlistCubit(storage: storage);
      await wishlist.attachUser("erin");
      wishlist
        ..toggleFavorite("p1")
        ..toggleFavorite("gone");
      wishlist.keepOnly({"p1", "p2"});

      expect(wishlist.state.productIds, {"p1"});
      await wishlist.close();
    });
  });
}
