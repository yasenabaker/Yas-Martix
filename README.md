# Yas-Martix: Flutter E-Commerce App

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)
![Dart](https://img.shields.io/badge/Dart-3.x-blue)
![State](https://img.shields.io/badge/State-Cubit%20(flutter__bloc)-purple)
![Tests](https://img.shields.io/badge/tests-23%20passing-success)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-green)

A complete shopping app: browse products by category and brand, search, pick colour and size,
manage a cart, apply a coupon, choose a payment method and address, and place an order.
Light and dark themes are supported throughout.

![Yas-Martix preview](screenshots/preview.jpg)

---

## What works

| Area | Details |
|---|---|
| Catalogue | 13 products, 7 brands, 5 categories loaded from `assets/data/catalog.json` |
| Browsing | Home, Store tabs per category, category pages grouped by brand, brand pages, "view all" lists with sorting |
| Search | Live search by product name or brand |
| Product details | Image gallery, colour and size choice (colour switches the photo), quantity, stock status, sale price and discount |
| Cart | Same product + same variation merges, quantity limited by stock, live badge on the cart icon |
| Checkout | Subtotal, shipping, tax and discount calculated in one place; coupons `YAS10` (10%) and `WELCOME20` (20%); payment method picker; selected address |
| Orders | Placing an order saves it (newest first) and clears the cart |
| Wishlist | Heart on any product, dedicated wishlist tab |
| Account | Addresses (add with validation, select, delete), profile editing, logout |
| Auth screens | Login, sign-up, forgot password with form validation and loading states |

## Architecture

Feature-first folders. Each feature keeps its screens, widgets and cubits together; shared code lives in `core/`.

```text
lib/
├── app.dart                      # MultiBlocProvider + MaterialApp
├── core/
│   ├── data/
│   │   ├── models/               # Product, Brand, Category, Review, CartItem, Address, Order, User
│   │   └── repositories/         # ShopRepository (contract) + LocalShopRepository (JSON)
│   ├── common/widgets/           # Reusable UI: product cards, brand cards, empty state, ...
│   ├── navigation/               # Named routes + typed route arguments
│   ├── theme/ constants/ helpers/ utils/
└── features/
    ├── store/cubits/catalog_cubit/
    ├── cart/cubits/cart_cubit/
    ├── checkout/cubits/checkout_cubit/
    ├── order/cubits/order_cubit/
    ├── wishlist/cubits/wishlist_cubit/
    ├── personalization/cubits/address_cubit/
    ├── product_details/cubits/product_details_cubit/
    ├── authentication/cubits/auth_cubit/
    └── <feature>/presentation/{screens,widgets}/
```

**Data flow:** `catalog.json` → `LocalShopRepository` → `CatalogCubit` → screens.
Screens never read data directly. They depend on the `ShopRepository` contract, so moving to
Firebase or a REST API means writing one new repository class. No screen changes.

**State:** app-wide cubits (catalogue, cart, wishlist, addresses, checkout, orders, auth) are
provided once in `App`. `ProductDetailsCubit` is created per product page by the router.

## Tests

```bash
flutter test
```

23 unit tests cover the catalogue file (every product points to a real brand, category and image),
pricing rules, the cart (merging, stock limit, removal), coupons and checkout totals, orders,
addresses and the wishlist.

## Run it

```bash
flutter pub get
flutter run            # Android / iOS
flutter run -d chrome  # Web
```

No API keys or backend are needed: the app runs fully offline with the bundled catalogue.

## Screenshots

| | | | |
|---|---|---|---|
| ![](screenshots/01_login.jpg) | ![](screenshots/02_home.jpg) | ![](screenshots/03_store.jpg) | ![](screenshots/04_category.jpg) |
| ![](screenshots/05_product_details.jpg) | ![](screenshots/06_product_options.jpg) | ![](screenshots/07_cart.jpg) | ![](screenshots/08_checkout.jpg) |
| ![](screenshots/09_payment_methods.jpg) | ![](screenshots/10_order_success.jpg) | ![](screenshots/11_orders.jpg) | ![](screenshots/12_wishlist.jpg) |
| ![](screenshots/13_search.jpg) | ![](screenshots/14_account.jpg) | ![](screenshots/15_addresses.jpg) | ![](screenshots/16_home_dark.jpg) |

## Current limits

- Data is local: the cart, orders and addresses reset when the app restarts.
- Authentication is a local demo (any valid e-mail signs in). Payments are not processed.
- Reviews are sample data shared by all products.

## Roadmap

- Firebase implementation of `ShopRepository` and Firebase Auth behind `AuthCubit`
- Persist cart and wishlist locally (Hive or shared_preferences)
- Order details screen and order status updates

## Credits

The UI design and the reusable theme/widget toolkit follow the e-commerce course by
**Coding with T** on YouTube. I rebuilt the state management with Cubit (`flutter_bloc`) and added
the data layer, repositories, business logic, search, coupons, validation and tests.

## Author

**Yasen Abaker**, Flutter Developer. [LinkedIn](https://www.linkedin.com/in/yasen-abaker-581b7529a)

Licensed under the MIT License.
