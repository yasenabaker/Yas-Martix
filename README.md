# Yas-Martix: Flutter E-Commerce App

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)
![Dart](https://img.shields.io/badge/Dart-3.x-blue)
![State](https://img.shields.io/badge/State-Cubit%20(flutter__bloc)-purple)
![Tests](https://img.shields.io/badge/tests-31%20passing-success)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-green)

A complete shopping app: browse products by category and brand, search, pick colour and size,
manage a cart, apply a coupon, choose a payment method and address, and place an order.
Light and dark themes are supported throughout.

![Yas-Martix preview](screenshots/preview_light.jpg)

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

**UI:** each screen only arranges sections; every section is its own widget in
`presentation/widgets/` (for example `checkout_screen.dart` →
`billing_details_card.dart`, `place_order_button.dart`, `payment_methods_bottom_sheet.dart`).

**State:** app-wide cubits (catalogue, cart, wishlist, addresses, checkout, orders, auth) are
provided once in `App`. `ProductDetailsCubit` is created per product page by the router.

## Tests

```bash
flutter test
```

31 tests:

- **23 unit tests:** the catalogue file (every product points to a real brand, category and image),
  pricing rules, the cart (merging, stock limit, removal), coupons and checkout totals, orders,
  addresses and the wishlist.
- **8 widget tests:** product card (title, brand, sale tag, prices, add to cart, wishlist heart)
  and cart screen (empty state, totals, + and − buttons). They use a fake repository.

## Run it

```bash
flutter pub get
flutter run            # Android / iOS
flutter run -d chrome  # Web
```

No API keys or backend are needed: the app runs fully offline with the bundled catalogue.

## Screenshots

### Light mode

| | | | |
|---|---|---|---|
| ![](screenshots/light/01_login.jpg) | ![](screenshots/light/02_home.jpg) | ![](screenshots/light/03_store.jpg) | ![](screenshots/light/04_category.jpg) |
| ![](screenshots/light/05_product_details.jpg) | ![](screenshots/light/06_product_options.jpg) | ![](screenshots/light/07_cart.jpg) | ![](screenshots/light/08_checkout.jpg) |
| ![](screenshots/light/09_payment_methods.jpg) | ![](screenshots/light/10_order_success.jpg) | ![](screenshots/light/11_orders.jpg) | ![](screenshots/light/12_wishlist.jpg) |
| ![](screenshots/light/13_search.jpg) | ![](screenshots/light/14_account.jpg) | ![](screenshots/light/15_addresses.jpg) | ![](screenshots/light/16_sign_up.jpg) |

### Dark mode

![Dark mode preview](screenshots/preview_dark.jpg)

| | | |
|---|---|---|
| ![](screenshots/dark/01_login.jpg) | ![](screenshots/dark/02_home.jpg) | ![](screenshots/dark/03_product_details.jpg) |
| ![](screenshots/dark/04_checkout.jpg) | ![](screenshots/dark/05_store.jpg) | ![](screenshots/dark/06_account.jpg) |

Screenshots are taken from the web build by `tools/screenshots/take_screenshots.py`,
which taps through the app like a user (open a product, pick a size, add to cart, apply a coupon, place an order).

## Current limits

- Data is local: the cart, orders and addresses reset when the app restarts.
- Authentication is a local demo (any valid e-mail signs in). Payments are not processed.
- Reviews are sample data shared by all products.

## Project notes

- [`docs/ISSUES_LOG.md`](docs/ISSUES_LOG.md): every problem found so far, its cause, the fix and where it lives. Check it before debugging.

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
