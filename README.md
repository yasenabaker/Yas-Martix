# Yas-Martix: Flutter E-Commerce App

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)
![Dart](https://img.shields.io/badge/Dart-3.x-blue)
![State](https://img.shields.io/badge/State-Cubit%20(flutter__bloc)-purple)
![Tests](https://img.shields.io/badge/tests-94%20passing-success)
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
| Reviews | Rating breakdown, review list, **write a review** (1–5 stars + comment with validation), **one review per user** that can be edited; the product's average and count update immediately |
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
    ├── product_details/cubits/reviews_cubit/
    ├── authentication/cubits/auth_cubit/
    └── <feature>/presentation/{screens,widgets}/
```

**Data flow:** `catalog.json` → `LocalShopRepository` → `CatalogCubit` → screens.
Screens never read data directly. They depend on the `ShopRepository` contract, so moving to
Firebase or a REST API means writing one new repository class. No screen changes.

**UI:** each screen only arranges sections; every section is its own widget in
`presentation/widgets/` (for example `checkout_screen.dart` →
`billing_details_card.dart`, `place_order_button.dart`, `payment_methods_bottom_sheet.dart`).

**Responsive helpers:** `core/extensions/responsive_extension.dart` holds the breakpoints
(`isPhone`, `isTablet`, `isDesktop`) and `textAwareHeight`.

**Don't repeat yourself:** anything used twice is built once in `core/common/widgets/` and
screens only pass what changes. `AppButton` is the only button style, `PageBody` gives every
screen the same scroll and padding, `StatusPageLayout` draws the success / verify / reset screens,
`ExpandableText` handles every "Read More", `asPrice` formats every price and `AppNavigator`
opens products and brands. Changing the design in one of these changes it everywhere.

**State:** app-wide cubits (catalogue, cart, wishlist, addresses, checkout, orders, reviews, auth) are
provided once in `App`. `ProductDetailsCubit` is created per product page by the router.

## Tests

```bash
flutter test
```

94 tests:

- **29 unit tests:** the catalogue file (every product points to a real brand, category and image),
  pricing rules, the cart (merging, stock limit, removal), coupons and checkout totals, orders,
  addresses, the wishlist and reviews (average rating, count, validation, one review per user).
- **12 widget tests:** product card, cart screen and the review form (errors, error clears
  when fixed, posting, editing your own review). They use a fake repository.
- **5 user-journey tests** (`test/flows/`): the real app tapped like a user. Buying with a coupon,
  login validation, wishlist, adding an address, writing then editing a review.
- **48 responsive tests** (`test/responsive/`): all 28 screens on 8 sizes (320 px phone up to
  1440 px desktop, including landscape and tablet), at 3 text sizes (1.0, 1.3, 2.0) and in light and
  dark. Any overflow or layout error fails the test and names the file and line.

The tests use the app's real Inter font (`test/flutter_test_config.dart`) so text widths match the device.

## Responsive design

- Columns follow the width: 2 on phones, 4 on tablets, 6 on desktop (`GridLayout`).
- Boxes that contain text grow with the user's text size (`context.textAwareHeight`).
- Text follows the phone's size setting up to 1.3x, so it grows for people who need it without breaking layouts.
- The home banners keep 16:9 and show side by side on wide screens.

## Run it

```bash
flutter pub get
flutter run            # Android / iOS
flutter run -d chrome  # Web
```

No API keys or backend are needed: the app runs fully offline with the bundled catalogue.

## Screenshots

Every screen in the app, taken from the running build. Light mode first, then dark mode.

### Light mode

#### Getting started

| | | | |
|---|---|---|---|
| ![](screenshots/light/01_onboarding.jpg) | ![](screenshots/light/02_login.jpg) | ![](screenshots/light/03_sign_up.jpg) | ![](screenshots/light/04_verify_email.jpg) |
| ![](screenshots/light/05_account_created.jpg) | ![](screenshots/light/06_forgot_password.jpg) | ![](screenshots/light/07_reset_password.jpg) |   |

#### Shopping

| | | | |
|---|---|---|---|
| ![](screenshots/light/08_home.jpg) | ![](screenshots/light/09_store.jpg) | ![](screenshots/light/10_category.jpg) | ![](screenshots/light/11_all_products.jpg) |
| ![](screenshots/light/12_all_brands.jpg) | ![](screenshots/light/13_brand_products.jpg) | ![](screenshots/light/14_search.jpg) | ![](screenshots/light/15_product_details.jpg) |
| ![](screenshots/light/16_product_options.jpg) |   |   |   |

#### Reviews

| | | | |
|---|---|---|---|
| ![](screenshots/light/17_reviews.jpg) | ![](screenshots/light/18_write_review_errors.jpg) | ![](screenshots/light/19_write_review_filled.jpg) | ![](screenshots/light/20_reviews_after_post.jpg) |
| ![](screenshots/light/21_edit_review.jpg) | ![](screenshots/light/22_reviews_after_edit.jpg) |   |   |

#### Cart & checkout

| | | | |
|---|---|---|---|
| ![](screenshots/light/23_cart.jpg) | ![](screenshots/light/24_checkout.jpg) | ![](screenshots/light/25_payment_methods.jpg) | ![](screenshots/light/26_order_success.jpg) |
| ![](screenshots/light/27_orders.jpg) |   |   |   |

#### Account

| | | | |
|---|---|---|---|
| ![](screenshots/light/28_wishlist.jpg) | ![](screenshots/light/29_account.jpg) | ![](screenshots/light/30_profile.jpg) | ![](screenshots/light/31_addresses.jpg) |
| ![](screenshots/light/32_add_address_errors.jpg) |   |   |   |

### Dark mode

![Dark mode preview](screenshots/preview_dark.jpg)

| | | | |
|---|---|---|---|
| ![](screenshots/dark/01_login.jpg) | ![](screenshots/dark/02_home.jpg) | ![](screenshots/dark/03_store.jpg) | ![](screenshots/dark/04_product_details.jpg) |
| ![](screenshots/dark/05_reviews.jpg) | ![](screenshots/dark/06_checkout.jpg) | ![](screenshots/dark/07_account.jpg) | ![](screenshots/dark/08_profile.jpg) |

Screenshots are taken from the web build by `tools/screenshots/take_screenshots.py`,
which taps through the app like a user (open a product, pick a size, add to cart, apply a coupon,
place an order, write a review, then edit it).
`tools/screenshots/export.py` turns them into the images above.

## Current limits

- Data is local: the cart, orders and addresses reset when the app restarts.
- Authentication is a local demo (any valid e-mail signs in). Payments are not processed.
- The catalogue's sample reviews are shared by all products; reviews written in the app reset on restart.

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
