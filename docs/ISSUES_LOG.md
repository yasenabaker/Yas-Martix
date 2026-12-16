# Issues Log

Every problem found while working on Yas-Martix: what happened, why, how it was fixed,
and where the fix lives. **Before debugging something, search this file first** (by ID or keyword).

How to add an entry: copy the template at the end, give it the next ID in its group,
and add one line to the index.

| Group | Meaning |
|---|---|
| `APP` | Bug or weakness in the app code |
| `TOOL` | Flutter / Dart tooling behaviour |
| `GIT` | Git and GitHub |
| `SHOT` | Screenshots and the screenshot script |
| `ENV` | The build environment |
| `SEC` | Security: data access, credentials, permissions |

## Index

| ID | Problem | Status |
|---|---|---|
| APP-01 | Screens showed the same hard-coded product everywhere | Fixed |
| APP-02 | 35 buttons did nothing (`onPressed: () {}`) | Fixed |
| APP-03 | Misspelled names (`spaceBtwItmes`, `Horizental`, ...) | Fixed |
| APP-04 | README promised Firebase, code had none | Fixed |
| APP-05 | Login and splash used the course's "T" logo | Fixed |
| APP-06 | Yas Martix logo looked tiny | Fixed |
| APP-07 | Phone validator rejected Egyptian numbers | Fixed |
| APP-08 | Risk of navigating twice after sign-up | Fixed |
| APP-09 | Widgets cast `state as CatalogLoaded` (crash risk) | Fixed |
| APP-10 | Default counter test always failed | Fixed |
| APP-11 | Unused HTTP helper with a broken URL | Fixed |
| APP-12 | Big screens with all UI in one `build` method | Fixed |
| APP-13 | Add-to-cart logic lived inside a widget | Fixed |
| APP-14 | No way to write a review | Fixed (new feature) |
| APP-15 | Form errors stayed visible after the input was fixed | Fixed |
| APP-16 | Short review comments were centred | Fixed |
| APP-17 | The store reply was centred, not aligned with the store name | Fixed |
| APP-18 | Same UI code repeated across screens (buttons, page padding, status screens, email field, price text, navigation) | Fixed |
| APP-19 | A user could post several reviews on the same product | Fixed |
| APP-20 | Inter font weights mapped wrong in pubspec | Fixed |
| APP-21 | Layouts broke on small phones, landscape and large text | Fixed |
| APP-22 | Home banner huge on tablet/desktop, indicator code duplicated | Fixed |
| APP-23 | Cart row overflowed with 10+ pieces on small phones | Fixed |
| TOOL-01 | `dart fix --apply` swapped imports for a package the project cannot use | Fixed, rule added |
| TOOL-02 | Analyzer reports "material.dart is deprecated" | Expected, ignore |
| TOOL-03 | `flutter pub get` edits `analysis_options.yaml` | Rule added |
| TOOL-04 | `dart format lib` reformatted files nobody changed | Rule added |
| GIT-01 | Pushed to `main`, but the default branch is `master` | Fixed, one cleanup left |
| SHOT-01 | README mixed light and dark screenshots | Fixed |
| SHOT-02 | Coupon code was not typed in the light run | Fixed |
| SHOT-03 | Tooltips, hover highlights and scrollbars in screenshots | Fixed |
| SHOT-04 | Tapping "Nike" or "My Orders" by exact text failed | Fixed |
| SHOT-05 | Order total looked wrong ($420.80 vs $383.00) | Not a bug |
| SHOT-06 | 10 screens were missing from the README | Fixed |
| SHOT-07 | Typing into the review box failed | Fixed |
| SHOT-08 | A script step failed because the previous one ended on another screen | Fixed |
| SHOT-09 | Editing a review mixed the new text into the old one | Fixed |
| SHOT-10 | A summary image sent in chat mixed light and dark again | Fixed |
| TEST-01 | Overflow tests failed with the default test font | Fixed |
| TEST-02 | `Flexible` inside a widget broke a parent `Row` | Fixed |
| TEST-03 | Saved cart leaked from one test into the next | Fixed |
| TEST-04 | Tests kept showing a replaced image | Fixed |
| TOOL-05 | `dart format lib/core` touched untouched files again | Fixed |
| ENV-01 | Flutter SDK and packages could not be downloaded | Fixed |
| SEC-01 | The course's "Remember Me" stores the password in plain text | Avoided |
| SEC-02 | Firestore was in test mode (open to anyone, then expired) | Fixed |
| SEC-03 | Admin access checked only inside the app | Fixed |
| SEC-04 | A customer could write their own `role` field | Avoided |
| SEC-05 | Order prices come from the phone (no server code on the free plan) | Mitigated |
| SEC-06 | Console paste added the new rules beside the old ones | Fixed |
| TOOL-06 | Flutter 3.50 marks `package:flutter/material.dart` deprecated | Open |
| TOOL-07 | `data_table_2` 3.x is built on `material_ui`, the rest of the app is not | Pinned 2.x |
| TOOL-08 | `flutter_launcher_icons` broke an Xcode build setting | Reverted |
| APP-24 | Admin logo nearly invisible: the logo file names were read backwards | Fixed |
| APP-25 | New logo (YM monogram): stacked logo too small in the login | Fixed |
| APP-26 | Ripples and list tiles invisible inside admin cards | Fixed |
| APP-27 | Dark theme: unticked checkboxes and blue links hard to read | Fixed |
| APP-28 | Brands: the course keeps brand–category links in a separate collection | Improved |
| APP-29 | "ONLINE STORE" looked like it started before the Y | Fixed |
| APP-30 | Dark theme: field labels invisible once a field has a value | Fixed |
| APP-31 | Products: course design for variations, images and stock | Improved |
| APP-32 | Admin radios / toggles in Flutter's default purple | Fixed (admin) |
| APP-33 | Table rows touching; buttons and chips not in Inter | Fixed |
| APP-34 | Orders: the course never checks prices or touches stock | Improved |
| SEC-07 | Promo codes were written in the app (anyone could read them) | Fixed |
| APP-35 | Media library on Cloudinary (Firebase Storage needs the paid plan) | Done |
| APP-36 | Tax and shipping were fixed in the app code | Fixed |
| APP-37 | The app crashed at start on the web (splash) | Fixed |
| APP-38 | No test customers or orders to try the panel with | Done |
| UI-01 | Button text touching/leaving its button; dark text on selected chips | Fixed + checked by tests |
| UI-02 | Pictures popped in over empty boxes while loading | Fixed |
| APP-43 | Demo data too thin to test (no products/banners, one face for every customer) | Fixed |
| APP-44 | App screens said "coming soon"; no privacy/terms/help pages | Fixed |
| APP-45 | Products could be saved with no description | Fixed |
| APP-46 | Media library empty after "Load demo data"; picker sheet not full screen | Fixed |
| SEC-08 | An order could give itself a discount, or skip tax and shipping | Fixed (rules) |
| SEC-09 | Hidden products and switched-off banners could be read by anyone | Fixed (rules + query) |
| SEC-10 | An account with an unverified email could place orders | Fixed (rules) |
| SEC-11 | Console publish: a JavaScript `replace` doubled the rules text | Caught before publishing |
| SEC-12 | Cloudinary unsigned preset is open to anyone who reads the web app | Open — settings to apply (see entry) |
| SEC-13 | Customer emails, phones and streets shown in full in the admin panel and screenshots | Fixed |
| UI-03 | Every demo order showed the same number "#DEMO-O" | Fixed |
| TOOL-06 | Screenshots: first onboarding animation empty, shadows drawn as black rings, payment sheet not opened | Fixed |
| APP-47 | An address was deleted with one tap, no question | Fixed |

---

## APP: app code

### APP-01: Same hard-coded product on every screen
- **Symptom:** every card said "Green Nike Air Shoes", every category was "Shoes".
- **Cause:** widgets had no parameters; text and prices were written inside them.
- **Fix:** added models, `ShopRepository` + `LocalShopRepository` (`assets/data/catalog.json`) and `CatalogCubit`. Widgets now take a `ProductModel` / `BrandModel` / `CategoryModel`.
- **Where:** `lib/core/data/`, `lib/features/store/cubits/catalog_cubit/`, product cards in `lib/core/common/widgets/products/products_cart/`.
- **Verify:** `test/data/catalog_test.dart`, `test/widgets/product_card_test.dart`.

### APP-02: Buttons that did nothing
- **Symptom:** 35 handlers were `() {}`.
- **Fix:** each one now calls a cubit or opens a screen. Features not built yet show "coming in the next version".
- **Find more:** `grep -rn "onPressed: () {}\|onTap: () {}" lib`.

### APP-03: Misspelled names
- **Cause:** typos copied across the project (`spaceBtwItmes` ×87, `Horizental`, `Elvated`, `Profress`, `branProducts`, `api_contants`, ...).
- **Fix:** renamed files with `git mv` and identifiers with `sed` in one commit (`refactor: fix misspelled ...`).
- **Rule:** fix a misspelled name everywhere at once, then run `flutter analyze`.

### APP-04: README described features that did not exist
- **Fix:** README rewritten to list only what works, with a "Current limits" section.
- **Rule:** never claim a feature in the README before it is in the code.

### APP-05 / APP-06: Logo
- **Cause:** `YImageStrings.lightAppLogo/darkAppLogo` pointed to `t-store-*` files; the real logo PNGs had large empty margins.
- **Fix:** cropped copies `assets/logos/yas_martix_logo_light.png` / `_dark.png`, used in `image_strings.dart` and the `flutter_native_splash` section of `pubspec.yaml` (then `dart run flutter_native_splash:create`).

### APP-07: Phone validator
- **Cause:** regex accepted exactly 10 digits (US format). `01012345678` has 11.
- **Fix:** `YValidator.validatePhoneNumber` accepts 10–15 digits with optional `+`, spaces and dashes.

### APP-08: Double navigation after sign-up
- **Cause:** `LoginForm` listens for `isLoggedIn` and navigates. If sign-up set `isLoggedIn` while the login screen was still in the stack, both would navigate.
- **Fix:** `signUp` saves the user without logging in. The success screen first removes all auth screens, then calls `AuthCubit.completeSignUp()`.
- **Where:** `auth_cubit.dart`, `SuccessScreenArgs.accountCreated()` in `success_screen.dart`.

### APP-09: Unsafe `as CatalogLoaded` casts
- **Cause:** cards did `context.read<CatalogCubit>().state as CatalogLoaded`, which throws if the catalogue is not loaded.
- **Fix:** `CatalogCubit.brandOf(product)` returns `null` until loaded; widgets handle `null`.
- **Find more:** `grep -rn "as CatalogLoaded" lib` should only match test helpers.

### APP-10: Failing default test
- **Fix:** deleted `test/widget_test.dart`; added unit tests (`test/data`, `test/cubits`) and widget tests (`test/widgets`). Run `flutter test`.

### APP-11: Placeholder HTTP helper
- **Cause:** `core/network/http_client.dart` had `https//your-base-api-url.com` (missing `:`) and was unused.
- **Fix:** removed it, the empty `api_constants.dart` and the `http` dependency.

### APP-12: Large screens
- **Rule (project style):** a screen only arranges sections; each section is its own widget file in `presentation/widgets/`.
- **Done for:** profile, settings, add address, checkout, home, store, category, product details, cart, search, login and sign-up forms.

### APP-13: Logic inside widgets
- **Cause:** "add the selected colour/size/quantity to the cart" was a static method on a widget.
- **Fix:** `ProductDetailsCubit.addSelectionToCart(CartCubit)`. Widgets call cubits; cubits hold the logic.

### APP-14: No way to write a review
- **Symptom:** the reviews screen only showed reviews; the original code had no "write" action.
- **Fix:** `ReviewsCubit` (`features/product_details/cubits/reviews_cubit/`), `WriteReviewScreen` + `WriteReviewForm` + `StarRatingInput`, a "Write a Review" button on the reviews screen. `ReviewsState.summaryFor(product)` combines catalogue and new reviews, used by `RatingAndShare`, `ProductReviewsLink` and `RatingSummarySection`.
- **Verify:** `test/cubits/reviews_cubit_test.dart`, `test/widgets/write_review_form_test.dart`.

### APP-15: Errors stayed after fixing the input
- **Symptom:** "Please write a few words" stayed under the review box after typing a valid comment, until Post was pressed again. Same behaviour in every form.
- **Cause:** forms validated only on submit.
- **Fix:** each form keeps `AutovalidateMode _autovalidateMode`, switched to `onUserInteraction` on the first submit (login, sign-up, forgot password, address, edit value, review).
- **Verify:** "the comment error disappears as soon as it is fixed" in `write_review_form_test.dart`.
- **Rule:** every new form follows the same pattern.

### APP-16: Short review centred
- **Cause:** the review card's `Column` used the default centre alignment; long texts hid it.
- **Fix:** `crossAxisAlignment: CrossAxisAlignment.start` in `user_review_card.dart`.

### APP-17: Store reply centred
- **Symptom:** in the grey "Yas-Martix Store" box the reply text sat in the middle instead of starting under the name.
- **Cause:** the box's inner `Column` had no `crossAxisAlignment`, so it centred; APP-16 fixed only the outer column.
- **Fix:** the box is now its own widget, `store_reply_card.dart`, with `CrossAxisAlignment.start` and full width.
- **Rule:** a `Column` of text inside a card always sets `crossAxisAlignment`.

### APP-18: Repeated UI code (Don't Repeat Yourself)
- **Symptom:** the same blocks were copied into many files: 16 full-width buttons (`SizedBox` + `ElevatedButton`), 16 screens with the same `SingleChildScrollView` + `Padding`, 3 status screens with the same image/title/subtitle layout, 3 email fields, 3 "Read More" texts, 6 price strings, 7 copies of the same navigation call, and the title/price block in both product cards. A design change had to be made in every copy.
- **Fix:** one shared widget per pattern; screens only pass what changes:
  - `core/common/widgets/buttons/app_button.dart`: `AppButton`, `AppButton.outlined`, `AppButton.text` (icon, loading, full width). Replaces `AuthSubmitButton`.
  - `core/common/widgets/buttons/bottom_action_bar.dart`: the bottom button area (Checkout, Place Order, Write a Review).
  - `core/common/widgets/layouts/page_body.dart`: scroll + default padding for 16 screens.
  - `core/common/widgets/layouts/status_page_layout.dart`: success, verify email, reset password.
  - `core/common/widgets/texts/expandable_text.dart`: description, review, store reply.
  - `features/authentication/presentation/widgets/email_field.dart`.
  - `core/extensions/price_extension.dart`: `240.asPrice` → `$240.00`.
  - `core/navigation/app_navigator.dart`: `openProduct`, `openBrand`, `writeReview`.
  - `products_cart/product_title_and_brand.dart` and `product_card_footer.dart` for both product cards (the horizontal card now also shows the old price on sale items).
- **Verify:** no `ElevatedButton`/`OutlinedButton` left in feature code except special shapes (onboarding circle, coupon Apply, black Add To Cart) and dialog/link `TextButton`s.
- **Rule:** before writing UI, look in `core/common/widgets/`. If a block appears a second time, make it a widget.

### APP-19: Several reviews from the same user
- **Symptom:** the same user could post unlimited reviews on one product, which inflated the count and skewed the average.
- **Fix:** like Google Play and Amazon, one review per user per product. `ReviewModel.userId` (account email); `ReviewsCubit.submitReview` updates the existing review instead of adding one; `ReviewsState.reviewOf(productId, userId)`; `my_review_extension.dart` (`watchMyReview` / `readMyReview`). The button reads "Edit Your Review" and the form opens with the saved stars and text and an "Update Review" button.
- **Verify:** "one review per user per product" in `reviews_cubit_test.dart`; "an existing review opens for editing" in `write_review_form_test.dart`.

### APP-20: Font weights mapped wrong
- **Symptom:** `pubspec.yaml` registered Inter Regular as 600 and Medium as 700 (same as Bold), so normal and medium text did not get the right file.
- **Fix:** Regular 400, Medium 500, SemiBold 600, Bold 700.

### APP-21: Layouts broke on small phones, landscape and large text
- **Found by:** `test/responsive/all_screens_responsive_test.dart` (every screen × 8 sizes × 3 text sizes × 2 themes).
- **Causes and fixes:**
  - Fixed-height boxes with text (product grid 280, categories list 80, horizontal card row 120): now `context.textAwareHeight(fixed:, text:)` from `core/extensions/responsive_extension.dart`; only the text part grows.
  - The grid always had 2 columns: `GridLayout` now picks columns from the width (2 on phones, 4 on tablet, 6 on desktop).
  - Text size above 1.3x broke every layout: `App` limits it with `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3)`, so text still grows for people who need it.
  - `SectionHeading`: the title is `Flexible` with ellipsis, so "View All" always fits.
  - `RememberMeAndForgotPassword`: `Wrap` instead of `Row` (goes to two lines on narrow screens), inside `SizedBox(width: double.infinity)`: without it the `Wrap` shrank to its content and the two texts sat next to each other (found in the screenshots, not by the tests).
  - `BottomAddToCart`: the button is `Flexible` with one-line text.
  - `EmptyState`: scrolls when the screen is short (landscape).
- **Rule:** no fixed height around text without `textAwareHeight`; every new screen is added to the `screens` list in the responsive test. Tests prove nothing breaks; screenshots prove it looks right: check both.

### APP-22: Home banner on wide screens
- **Symptom:** on desktop one banner filled the whole width (about 800 px high). The indicator dots were written twice and always showed 3.
- **Fix:** `promo_slider.dart` caps the height at 240 and shows several 16:9 banners side by side; dots moved to `promo_slider_indicator.dart`, counted from the banners.
- **Note:** the responsive test does not catch this (nothing overflows), so wide screens are also checked by screenshot.

### APP-23: Cart row overflowed with 10+ pieces on small phones
- **Symptom:** on a 320px phone with large text, a cart line with a two-digit quantity and a 4-digit total overflowed by 7.6px.
- **Cause:** the quantity buttons and the total price sat in a `Row` with no part allowed to shrink.
- **Fix:** the price is `Flexible` + `FittedBox(scaleDown)`; the quantity number keeps a 2-digit width so the buttons do not jump from 9 to 10.
- **Where:** `cart_item.dart`, `product_quantity_with_add_remove_button.dart`
- **Verify:** responsive case "cart, large quantities" (every product at its full stock).
- **Rule:** every `Row` that shows a number that can grow (price, quantity, count) needs a part that can shrink.
### APP-24: Admin logo nearly invisible
- **Symptom:** the sidebar logo on the light theme showed only a faint mark.
- **Cause:** `darkAppLogo` is the logo *for dark backgrounds* (white letters); it was used on the white sidebar.
- **Fix:** `dark ? darkAppLogo : lightAppLogo`, as the customer app's login already does; the extra "Yas-Martix" text next to it was removed because the logo already contains the name.
- **Verify:** `ADMIN_SHOTS=1 flutter test test/admin/screenshots --update-goldens` and look at `test/admin/screenshots/out/`.
- **Rule:** look at every new screen in both themes before committing.
### APP-25: New logo (YM monogram)
- **Change:** Option C of the logo study (https://claude.ai/artifact/Rm3HtT5H5wq6cry2RXUo64), chosen Dec 2026: an upright M whose middle forms a Y with a blue stem, "Yas Martix" in Space Grotesk, "ONLINE STORE" in Inter.
- **Symptom found while applying it:** the stacked logo (mark above the name) at the login's 90 px height made "ONLINE STORE" unreadable, and it touched "Welcome Back".
- **Fix:** the horizontal logo (mark beside the name) is the app's logo everywhere (`assets/logos/yas_martix_logo_{light,dark}.png`, 56 px high, a section gap before the title); the stacked one stays in `docs/brand/`.
- **Files:** splash marks `assets/logos/splash_mark_{light,dark}.png`; app icon `docs/brand/app_icon.png` (+ adaptive foreground) -> `dart run flutter_launcher_icons` (then see TOOL-08); splash -> `dart run flutter_native_splash:create`; web icons and favicon in `web/`. All rendered by `tools/brand/render_logo.py`.
- **Follow-up (Tikno's review):** "ONLINE STORE" did not line up with "Yas Martix". The renderer now measures both lines' ink and sets the tagline's letter spacing so it starts under the Y and ends under the x (within 1 px).
- **Rule:** a logo is checked at its real size in every place it shows (login, sidebar, launcher shapes), not only in the design.
### APP-26: Ripples and list tiles invisible inside admin cards
- **Symptom:** a `CheckboxListTile` in the category form threw "ListTile background color or ink splashes may be invisible".
- **Cause:** `AdminCard` painted its background with a coloured `Container`, which hides ink drawn by `Material` below it.
- **Fix:** the card's colour is a `Material` (shadow on a plain `DecoratedBox` around it), so every page's buttons and tiles show their ripple.

### APP-27: Dark theme: unticked checkboxes and blue links hard to read
- **Symptom:** in the dark admin tables the row checkboxes were almost invisible, and blue names on the grey card measured 1.8:1 (text needs 4.5:1).
- **Cause:** the dark checkbox theme set no border; `data_table_2` also uses its own checkbox theme; the dark card (#4F4F4F) was too light for blue text.
- **Fix:** grey 2 px border for unticked boxes in the dark theme (customer app too), passed to the table; `AdminColors`: dark page #232323, card #272727 with a border, link blue #8EA0FF (6.1:1). Buttons keep the brand blue. Chart grid dimmed in dark.
- **Rule:** every new colour pair is measured, not judged by eye.

### APP-30: Dark theme: field labels invisible once a field has a value
- **Symptom:** in dark mode "Product Title", "Brand", "Price" disappeared above filled fields (customer app too).
- **Cause:** the course's dark input theme sets the floating label to black, and the focused border to black12.
- **Fix:** white floating label and grey focused border in the dark theme.

### APP-31: Products: the course's design for variations, images and stock
- **Course:** any attribute names; every variation needs its own price; product stock typed separately from variation stock; thumbnail and extra images in two fields.
- **Here:**
  - Variations are colour × size, because those are the only pickers the app shows. Each has its own stock; price, sale price and picture are optional (empty = the product's).
  - The product's stock, colours and sizes are worked out from its variations when saving, so they can never disagree. Regenerating variations keeps what was already typed.
  - One image list; the first is the thumbnail.
  - "Hidden" products stay in the panel and are dropped from the store and from saved carts.
  - The customer app now uses the chosen variation's stock and price (product page, cart, order lines), so an order can't take more than that colour/size has.
- **Rules:** `validProduct` (keys, title, price > sale price, whole-number stock ≥ 0, 1–10 images, 1–10 categories, ≤ 100 variations). 31 emulator tests.
- **Open:** checking each variation's fields on the server needs a Cloud Function (paid plan); the form checks them. Orders change the stock since APP-34.

### APP-32: Admin radios and toggles in Flutter's default purple
- **Cause:** the shared theme sets no colour scheme, so Material widgets fall back to purple.
- **Fix:** the admin panel sets the brand blue as its colour scheme. **Open:** the customer app has the same gap; to fix during polish (checked screen by screen).

### APP-33: Table rows touching; buttons and chips not in the app's font
- **Symptom (Tikno, products on mobile):** the product pictures touched each other. Buttons and chips showed only blocks in the review screenshots.
- **Cause:** rows were 48 px for 48 px pictures. The button, chip, app-bar and field themes (from the course) set a `TextStyle` without a font, so they fell back to Roboto instead of Inter (a font the tests don't have, hence the blocks).
- **Fix:** 64 px rows (table height grows to fit 10 rows), compact chips in the brands table, brand logos on a light tile (black logos were invisible in dark mode), `fontFamily: "Inter"` in those themes. The review screenshots also load Flutter's icon font now.
- **Rule:** before sending screenshots, look at every page in light and dark at desktop and mobile, not just the new one.

### APP-34: Orders: the course never checks prices or touches stock
- **Course:** a table, a details page and a status dropdown; stock and "sold" never change; the phone's prices are trusted.
- **Here:**
  - **Price check (SEC-05):** a pending order shows whether every line has the store's current price (colour/size included) and whether its subtotal is the sum of the lines; the table marks pending orders that don't.
  - **Stock:** confirming an order (Processing, Shipped or Delivered) takes its pieces from the product or the exact variation and adds them to "Sold"; cancelling after that puts them back. One Firestore transaction with the status change, so both happen or neither. Short stock refuses the change and says what is missing. A pending order holds no stock, so unpaid orders can't block the store.
  - A confirmed order can't be deleted until it is cancelled (its pieces would be lost).
  - Status filter with counts; search by order number, customer name or email.
- **Open:** a Cloud Function (paid plan) could check prices when the order is written; until then the admin confirms after the check.

### SEC-07: Promo codes were written in the app
- **Symptom:** `YAS10` and `WELCOME20` were a list inside `CheckoutCubit`; anyone could read them from the app, and nobody could add, stop or end a code without a new release. The course's sidebar has Coupons but never builds them.
- **Fix:** Coupons page in the admin: code, percent (≤ 90%) or fixed amount, minimum order, end date, active, and how many orders used it. Codes live at `coupons/{CODE}`: the app reads only the code the customer types (`get`), never the list (`list` is admin only). The discount is worked out again from the code at every total, so it drops to 0 if the cart falls below the minimum. Orders keep the `couponCode`.
- **Check:** the Orders price check (APP-34) now also flags a discount without a code, an unknown code, or a discount that isn't what the code gives.
- **Open:** a per-customer or total use limit needs a counter the customer would write; left out until there is server code.

### APP-35: Media library on Cloudinary
- **Course:** Firebase Storage, which needs the paid Blaze plan.
- **Here:** pictures go to Cloudinary (free plan) with an *unsigned upload preset*; a record of each goes to Firestore `media/{id}` (admin only; the rules accept only `https://res.cloudinary.com/...` links up to 5 MB). Folders: products, categories, brands, banners, users. Several files at once; each is checked first (JPG, PNG, WebP, ≤ 5 MB) and a bad one doesn't stop the others. Every picture field in the panel now has two tabs: **Media library** (that folder's uploads) and **App images** (bundled).
- **Setup (done 2026-12-16 by Claude in Tikno's signed-in console):** cloud name `inazwvpv`; upload preset `yas_martix_admin`: Unsigned, allowed formats `jpg,png,webp`, *Disallow public ID* on (no overwriting). Both are defaults in `CloudinaryConfig`, so no `--dart-define` is needed. Checked with a real upload: an 8×8 test picture went to `yas-martix/products`. The free plan has no per-preset size limit, so the 5 MB limit is the app's (and the Firestore rule's).
- **Security:** the API secret is never in the app. "Remove" takes a picture out of the library only; deleting the file on Cloudinary needs the secret, so it's done in the Cloudinary console. An unsigned preset lets anyone who finds it upload into that folder; the limits above keep that small.

### APP-36: Tax and shipping were fixed in the app code
- **Course:** `YPricingCalculator` always returns 10% tax and $5 shipping ("lookup ... from an API" comments); the Settings page saves values the app never reads.
- **Fix:** Settings page writes `settings/store` (store name, tax %, shipping fee, free shipping over an amount); the app's checkout reads it with the catalogue, so a change applies to the next order. Defaults stay 10% / $5 until the admin saves. `YPricingCalculator` removed.
- **Check:** the Orders price check also compares an order's shipping and tax with the current settings (an order placed before a change can show a difference: that is expected).
- **Profile page:** first/last name, username, phone (the rules don't let the email or the admin role change), and a password-reset email instead of typing a new password in the panel.

### APP-37: The app crashed at start on the web
- **Symptom (Tikno, Chrome):** `Did you forget to run "dart run flutter_native_splash:create"? Could not run the JS command removeSplashFromWeb()`.
- **Cause:** the native splash is set up for Android and iOS only (`web: false`), but `main()` called it on every platform.
- **Fix:** `preserve()` and `remove()` only when not on the web.

### APP-38: Demo data
- **Dashboard → "Load demo data":** imports the sample catalogue if the store is empty, then 12 customers (Egyptian names, addresses), 36 orders over the last six months (every status, some with YAS10), the codes YAS10 / WELCOME20 / EID50, and 3 home banners (only if there are none).
- Built from the real catalogue with the store's tax and shipping, so the Orders price check passes. Fixed seed: same data each time.
- Demo customers have ids `demo-...` and every demo document has `isDemo: true`. **"Remove demo data"** deletes exactly those customers (with addresses) and orders; products, codes and banners stay.
- **Rules:** an admin may create users/addresses only under `demo-...` ids with `isDemo: true` (never a role), and demo orders only for demo customers, with totals that add up. 38 emulator tests.
- Demo orders never move stock: changing their status (even cancelling a delivered one) leaves the products' stock as it is.

### APP-29: "ONLINE STORE" looked like it started before the Y
- **Symptom:** the O sat under the tip of the Y's top arm, so to the eye it started before the Y (the eye compares it with the part of the Y right above it).
- **Cause:** the script lined up glyph boxes, and the tip of the arm is the Y's leftmost point.
- **Fix (Option B, chosen by Tikno from 3 prototypes):** `tools/brand/render_logo.py` measures real pixels on a 4x render: the O starts under the middle of the Y's left arm, the E ends at the x's right edge (error ≤ 0.25 px). Re-rendered the app logos and the stacked logos.

### APP-28: Brand–category links in a separate collection (course design)
- **Course:** a `BrandCategory` collection with one document per link; the brands table reads it with an extra query per page and deleting a brand leaves orphan links.
- **Here:** a `categoryIds` list on the brand itself (max 30, checked by the rules). One read for the table, one write per save, nothing to clean up. The import fills it from the products of each brand; unknown ids are dropped when saving.
- **Also:** a brand that still has products cannot be deleted (the course deletes it and leaves the products pointing at nothing).
---

### APP-39: Media library did not follow the course (videos 92-96)
- **Symptom:** The Media page read every picture at once. Uploads went through a plain list. The picker was a dialog that read the library again each time it opened. The header had the admin on the left and no bell.
- **Cause:** The first version was built before the course screenshots were compared side by side.
- **Fix:**
  - Pictures are read 20 at a time per folder (`where folder`, `orderBy(documentId)`, `startAfter`), with a "Load More" button.
  - Ids count down in time, so the newest come first and no composite index is needed.
  - `MediaCubit` is now app-wide, so a folder already read is not read again by any picker.
  - New `MediaUploader`: drop zone (web), Select Images, Select Folder, Remove All, Upload (n), and the "Uploading Images" dialog.
  - New `MediaGrid`: Media Folders dropdown, tiles, and Load More.
  - A tapped picture opens with Image Name, Copy URL, size and Delete Image.
  - The picker is now a bottom sheet with Close and Add. It takes one picture (thumbnail, logo, banner) or several (`pickImages`), and keeps an "App images" tab.
  - Header: bell, then the avatar, name and email at the far right. The search hint is now "Search anything...".
  - `AdminLayout` gets `actions` at the right of the title, and a back arrow on sub-pages.
- **Where:** `lib/admin/features/media/`, `lib/admin/core/media/image_picker_dialog.dart`, `lib/admin/core/layout/`, `media_repository.dart`
- **Verify:** `test/admin/media_test.dart`: 20 per page, no second read, newest-first ids, and the picker reads once. Screenshots: `media_*`, `media_*_details`, `banners_create_*_picker`.
- **Rule:** Before calling an admin page done, compare it with the course screenshot.

### APP-40: Product form did not follow the course (videos 100-103)
- **Symptom:**
  - Colours were picked as chips and sizes were added one at a time.
  - Every variation was open, so the form was very long.
  - Save sat at the end of the page.
  - The thumbnail and the extra pictures were in one field.
- **Fix:**
  - "Add Product Attributes": Attribute Name (Color or Size), then values separated by `|`, then Add.
    - Colours are matched to the names the app can draw. An unknown colour is refused with the list of allowed ones.
    - Repeats are dropped, and sizes are limited to 20 characters.
  - "All Attributes" lists each attribute with its values, which can be removed one by one or all together.
  - Variations fold open and closed. The title shows the stock, or "Out of stock" in red. "Remove Variations" asks first.
  - Product Type is chosen with radio buttons, and the card is named "Stock & Pricing".
  - "Product Thumbnail" takes one picture. "All Product Images" takes several from the media sheet, with the chosen ones ticked.
  - Discard and Save stay fixed at the bottom (new `AdminLayout.bottomBar`). On phones they share one row.
- **Where:** `lib/admin/features/products/presentation/`, `lib/admin/core/layout/admin_layout.dart`
- **Verify:** `test/admin/attributes_test.dart` and `products_test.dart`. Screenshots: `products_create_*`, `products_edit_*`.

### APP-41: Customer, order and profile pages did not follow the course (videos 109-112)
- **Symptom:**
  - Customer details: totals were shown in a grid, all addresses were listed, and the orders were not a table and could not be opened.
  - Order details: there was no Contact Person or Billing card, and the payment method was off on its own.
  - Profile: the picture was small and could not be changed.
- **Fix:**
  - **Customer:**
    - "Customer Information" lists Username, Country, Phone, Last Order with its id, Average Order and Registered.
    - "Shipping Address" shows the default address.
    - "Orders" shows "Total Spent … on N orders", a search box, and an Order ID / Date / Items / Status / Amount table. A row opens the order.
    - Products, coupons and settings are read only when the first order is opened.
  - **Order:** the payment method sits in Order Information. The side cards are Customer, Contact Person, Shipping Address, and Billing Address ("same as shipping", because the app asks for one address).
  - **Profile:**
    - A large avatar with a camera button. The picture uploads to the Media library's Users folder and is saved as `profilePicture`.
    - The app shows only `https://res.cloudinary.com/.../image/upload/` links (`UserModel.isPictureUrl`).
    - The rules allow the owner to set `profilePicture` only to such a link, up to 500 characters (`validPicture`).
- **Where:** `customer_details_*`, `order_details_screen.dart`, `profile_*`, `user_model.dart`, `user_repository.dart`, `firestore.rules`
- **Verify:**
  - `customers_test.dart`: totals, and opening an order.
  - `profile_settings_test.dart`: the upload, and bad links refused.
  - Emulator: 39/39, including "a profile picture must be a Cloudinary https link".
  - Rules published on 2026-12-16 at 18:43.

### APP-42: The store logo could not be changed (course video 113)
- **Symptom:** The course changes the app logo from Settings, and the menu shows it. Ours had no logo setting.
- **Fix:**
  - `StoreSettings.logo` holds a Cloudinary link. Empty means the logo bundled with the app.
  - The Settings page has a logo card with a camera button. It uploads to the Media library's new "App" folder and saves the link straight away. Saving the other settings keeps the logo.
  - `SettingsCubit` is now one for the whole panel (one read). When a logo is set, the sidebar shows it with the store name.
  - Rules: `logo` must be empty or a Cloudinary https link (`validPicture`). The `app` media folder is allowed.
- **Where:** `store_settings.dart`, `settings_cubit.dart`, `settings_screen.dart`, `admin_sidebar.dart`, `media_model.dart`, `firestore.rules`
- **Verify:**
  - `profile_settings_test.dart`: the logo upload, and a bad link refused.
  - Emulator: 39/39, with the logo cases in the settings test.
  - Rules published on 2026-12-16 at 19:05.
- **Note:** While publishing, an old rules version (10:17) was opened by mistake. Nothing was published from it. The draft was refilled from the repo and checked by length and checksum before Publish.

### UI-01: Text outside its button, dark text on selected chips (reported by Tikno)
- **Symptom:**
  - The "Add" in the picture sheet ran past the edge of its button.
  - Selected filters ("All", "Pending"…) had black text on the blue fill, while their check mark was white.
  - On a 320 px phone with large text, "Add To Cart" was cut off.
- **Cause:**
  - The elevated-button theme had vertical padding only, so a button sized to its text had no side room.
  - The chip theme used one dark label colour for every state.
  - FilterChip ignores the theme's selected label style.
- **Fix:**
  - Elevated buttons now have 24 px side padding.
  - Chip theme: `secondaryLabelStyle` is white (ChoiceChip).
  - New shared `AppFilterChip` gives ticked chips a white label (FilterChip).
  - "Add To Cart" scales down to fit instead of being cut off.
  - A state-based label style (`WidgetStateTextStyle`) was tried first. It made the unselected chips' text blank, and the screenshot showed it, so it was replaced.
- **Verify:** `test/helpers/ui_checks.dart` runs on every page and size of both apps (admin matrix and customer matrix) and fails when:
  - text touches or leaves its button, measured on screen after any scaling;
  - a button or chip label is cut off;
  - a selected chip has dark text;
  - an unselected chip has white text in light mode.
- **Rule:** Every new screen goes into the matrices. A UI error the user can see must be one a test can catch.

### UI-02: Pictures popped in over empty boxes
- **Symptom:** On the web, list rows showed empty picture boxes first, then the pictures appeared one by one.
- **Fix:**
  - New `AppPicture` widget: the picture fades in over 250 ms, and a broken link shows a quiet icon.
  - Every admin picture and the shared image widgets (`RoundedImage`, `CircularImage`…) use it.
  - `AdminListTable(imagesOf:)` starts loading the pictures as soon as the list arrives (`AppPicture.preload`) for products, brands, categories, banners and customers.
  - Follow-up (Tikno: "show that it is still loading, like the course"): while a picture loads, the course's **shimmer** (`YShimmerEffect`, `shimmer` package) fills its place, then the picture fades in.
  - The Media grid shows shimmer tiles while a folder or "Load More" is read.
  - Screenshot: `products_desktop_*_loading.png`. It is captured before any file is read: the image cache is cleared and only frames are pumped.

### APP-43: Demo data too thin to test with
- **Fix:**
  - "Load demo data" now adds **27 demo products** (ids `demo-product-NN`, each with a description, some on sale, one out of stock, some featured), so the tables have several pages.
  - It also adds **6 demo banners** (`demo-banner-N`, one hidden) and gives each of the 12 customers **their own illustrated avatar**: `assets/images/user/avatars/`, drawn by `tools/brand/render_avatars.py`, no real people.
  - Demo orders also use the demo products.
  - "Remove demo data" removes the demo products and banners too, by id prefix. The catalogue and promo codes stay.
- **Security:** Demo customers may only point `profilePicture` at one of the bundled avatars (`validDemoProfile`). Real customers still need a Cloudinary link.
- **Verify:** `demo_data_test.dart` checks that every file exists, the pictures are all different, and the prices pass the store's checks. Emulator: the avatar and demo product/banner cases.

### APP-44: App screens said "coming soon"; no privacy, terms or help pages
- **Fix:**
  - New `pages/{id}` documents: help, shipping, privacy, terms and about. Each has default text and is edited in the admin's new **Store Pages** page (editor with a live preview and "Restore the default text").
  - Customer app:
    - New **Help & Legal** section in Profile, and a `StorePageScreen`.
    - The sign-up "Privacy Policy" and "Terms of Use" links now open those pages.
    - The four "coming soon" tiles became real screens: **Payment Methods**, **My Coupons** (codes used and how much each saved, plus how to apply one), **Notifications** (choices saved per account) and **Account Privacy**.
- **Rules:** Everyone can read pages. Only an admin can write them: only those five ids, `title` 1-80 characters, `body` up to 20 000.
- **Verify:** `test/flows/store_info_test.dart`, `test/admin/store_pages_test.dart`, both screen matrices, and the emulator "store pages" test.

### APP-45: Products could be saved with no description
- **Fix:** The product form requires a description of at least 20 characters (`validateDescription`). The app's product page shows a short note instead of an empty space when an older product has none.

### APP-46: Media library empty after "Load demo data"; picker sheet not full screen (reported by Tikno)
- **Symptom:**
  - The Media page and the picture sheet showed "No pictures in this folder yet" for every folder, even after loading demo data.
  - The sheet was 1200 px wide and 85% tall. The course's sheet covers the whole screen.
- **Cause:** The Media library reads the `media` collection, and demo data never wrote to it. The demo products used bundled pictures directly.
- **Fix:**
  - "Load demo data" now adds the **67 bundled pictures** as Media library entries (`demo-media-NNN`) in every folder: 25 products (so "Load More" shows), brands, categories, banners, the 12 customer avatars, and the app logos.
  - The list of files, with their real sizes in bytes and pixels, is generated by `tools/brand/list_demo_media.py` into `lib/core/data/demo/demo_media.dart`.
  - "Remove demo data" deletes them again.
  - The sheet now covers the whole screen (`constraints: BoxConstraints()`, `initialChildSize: 1`).
- **Rules:** A media record may point at a bundled file (`assets/images|icons|logos/...`, no `..`) only with a `demo-media-N` id (`validDemoMedia`). Everything else still needs a Cloudinary link. Published on 2026-12-16 at 20:22.
- **Screenshots:** Pictures fade in (UI-02), so the screenshot script now waits for them (`_waitForPictures`) before capturing.
- **Verify:** `demo_data_test.dart` checks that every folder has pictures, Products has more than one page, and each file's size matches. Emulator: the "demo media" test (43/43).

## TOOL: Flutter / Dart tooling

### TOOL-01: `dart fix --apply` swapped the imports
- **Symptom:** 139 files suddenly imported `package:material_ui/material_ui.dart`; the analyzer showed many errors.
- **Cause:** a newer Flutter (3.47+) moved Material to a separate package, and `dart fix` migrated to it. The project's SDK does not have that package.
- **Fix:** `sed` back to `package:flutter/material.dart` and `package:flutter/cupertino.dart`.
- **Rule:** **do not run `dart fix --apply`** on this project with a newer SDK than the one in `pubspec.yaml`.

### TOOL-02: "material.dart is deprecated" infos
- **Cause:** same as TOOL-01, only on Flutter 3.47+.
- **Action:** ignore them. When checking the code, filter them out:
  `flutter analyze | grep -v "is deprecated and shouldn't"`.

### TOOL-03: `analysis_options.yaml` changes by itself
- **Cause:** newer `flutter pub get` / `flutter analyze` adds an `analyzer: exclude:` block.
- **Rule:** `git checkout analysis_options.yaml` before committing, unless you meant to change it.

### TOOL-05: Formatting a folder touched untouched files again
- **Cause:** `dart format lib/core` instead of the exact files (same as TOOL-04).
- **Fix:** `git checkout` of the 14 untouched files. **Rule:** pass only file paths that `git status` shows as changed.

### TOOL-04: `dart format lib` touched untouched files
- **Rule:** format only the files you changed:
  `dart format $(git status --short | awk '{print $2}' | grep '\.dart$')`.

---

## GIT

### GIT-01: Pushed to `main`, default branch is `master`
- **Cause:** assumed the default branch was `main`.
- **Fix:** pushed to `master`. Check first with `git ls-remote --symref origin HEAD`.
- **Left to do:** delete the extra remote branch `main` from GitHub (Branches page). Deleting it from the build environment was refused by its network proxy.

---

## SHOT: screenshots

The script is `tools/screenshots/take_screenshots.py`. The comments in it point back to these IDs.

### SHOT-01: Light and dark mixed together
- **Cause:** a dark checkout image was used in the light gallery because the light run missed the coupon (SHOT-02).
- **Fix:** `screenshots/light/` and `screenshots/dark/`, separate README sections, separate preview images.
- **Rule:** never mix themes in one gallery; retake instead of substituting.

### SHOT-02: Coupon not typed
- **Cause:** Playwright `fill()` does not reach Flutter web text fields.
- **Fix:** `type_into_first_textbox()`: click the field, then `keyboard.type(..., delay=80)`.

### SHOT-03: Tooltips, highlights and scrollbars
- **Cause:** the mouse stayed on the last tapped button (tooltip), on a tab (hover highlight) or over a scroll area (web scrollbar).
- **Fix:** `shot()` moves the mouse outside the page (`1500,1500`) and waits 1.8 s before capturing.

### SHOT-04: Exact-text taps failed on tiles
- **Cause:** Flutter merges a tile's title and subtitle (or brand name and product count) into one semantics node, so exact text "Nike" does not exist on its own.
- **Fix:** tap a unique part, e.g. "In-progress and completed orders" or "4 products".

### SHOT-05: "Wrong" order total
- **Not an app bug.** In that run the coupon was not typed (SHOT-02), so the order was correctly placed without the discount. Checkout and the saved order always use the same `CheckoutSummary`.

### SHOT-06: Screens missing from the README
- **Cause:** the first script only followed the purchase journey; onboarding, auth screens, profile, add address, all products, all brands, brand page and reviews were skipped.
- **Fix:** the script now opens screens that need no state by URL (`url_screens`) and the rest through steps (`lists`, `reviews`, `forgot_password`). The README groups them by journey.
- **Rule:** when a route is added to `app_router.dart`, add it to the script and the README.

### SHOT-07: Typing into the review box failed
- **Cause:** `get_by_role("textbox").first` matched a hidden Flutter input.
- **Fix:** click the box by position under its label ("Your review"), then type.

### SHOT-08: Step depended on where the previous step ended
- **Cause:** `tabs` ends on the search screen, so `lists` could not find "View All".
- **Fix:** `lists` starts with `back(page)`.
- **Rule:** each step should start by going to a known screen.

### SHOT-09: Edited review text mixed with the old text
- **Symptom:** in the dark run the edited review read "Very comfortable atill comfortable…".
- **Cause:** `Control+A` was pressed before the Flutter text field had focus, so nothing was selected.
- **Fix:** wait 0.8 s after clicking, go to the end and delete with Backspace, then type.
- **Also:** README images are now produced by `tools/screenshots/export.py`; its lists decide which screens appear and their order (no manual renaming).

### SHOT-10: Light and dark mixed again in a summary image
- **Symptom:** the image sent with the review update had 3 light screens and 1 dark screen side by side (same mistake as SHOT-01).
- **Cause:** SHOT-01's rule was applied to the README and previews, but not to the quick images made by hand for chat.
- **Fix:** sent two separate images, one light and one dark.
- **Rule:** every image, including the ones sent in chat, contains one theme only. When both themes matter, send two images.

---

### TOOL-06: Flutter 3.50 marks `package:flutter/material.dart` deprecated
- **Symptom:** `flutter analyze` shows ~160 infos: "Use package:material_ui/material_ui.dart instead".
- **Cause:** Flutter 3.50 (stable, Dec 2026) moves Material out of the framework into its own package.
- **Fix:** planned as one separate migration commit for the whole app, so it does not mix with feature work. Errors and warnings stay at zero.

### TOOL-07: `data_table_2` 3.x is built on `material_ui`
- **Symptom:** `PaginatedDataTable2` would not accept the app's `DataTableSource` ("can't be assigned").
- **Cause:** version 3 moved to the new `material_ui` package (see TOOL-06); its `DataTableSource`, `Theme` and `Material` are different classes from `flutter/material`'s, so mixing them would also lose the app's theme.
- **Fix:** pinned `data_table_2: ^2.6.0` (2.8.0 uses `flutter/material`). Move to 3.x in the same commit as the TOOL-06 migration.

### TOOL-08: `flutter_launcher_icons` broke an Xcode build setting
- **Symptom:** after generating the icons, `project.pbxproj` had `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = AppIcon` (was `YES`), which can break the iOS build.
- **Cause:** the tool's search-and-replace for the app icon name also matches this setting.
- **Fix:** `git checkout -- ios/Runner.xcodeproj/project.pbxproj` after every run (the icon images are not in that file).
- **Rule:** review the diff of every generator, not only its success message.

## TEST: tests

### TEST-01: Default test font gave false overflows
- **Symptom:** the first responsive run reported overflows on an iPhone screen that looked fine in the browser.
- **Cause:** widget tests draw text with a wide built-in font, not Inter.
- **Fix:** `test/flutter_test_config.dart` loads the real Inter files before every test.

### TEST-02: `Flexible` inside a widget broke a parent `Row`
- **Symptom:** after making `SectionHeading`'s title `Flexible`, the product page threw "non-zero flex but unbounded width".
- **Cause:** `ProductReviewsLink` puts `SectionHeading` inside another `Row`, which gives it unlimited width.
- **Fix:** wrap it in `Expanded` there. **Rule:** a widget that contains `Flexible`/`Expanded` must be `Expanded` when placed in a `Row`.

### TEST-03: Saved cart leaked from one test into the next
- **Symptom:** the "empty cart" screen failed only when the whole responsive file ran, never alone.
- **Cause:** the cart is now saved per user on the device; the in-memory device storage was shared by all tests in a file, so quantities kept growing.
- **Fix:** `testDependencies()` clears the device storage before it creates `AppLocalStorage` (clearing later in `pumpApp` was too late: the storage already pointed at the old data). The growing quantity also revealed APP-23.
- **Rule:** anything an app start reads (storage, fakes) is created fresh per test.
### TEST-04: Tests kept showing a replaced image
- **Symptom:** after replacing `yas_martix_logo_light.png`, test screenshots still showed the old logo.
- **Cause:** `flutter test` copies assets to `build/unit_test_assets` and does not refresh a file replaced under the same name.
- **Fix:** `rm -rf build/unit_test_assets` before testing after any asset change.
- **Rule:** replacing an asset = clear that folder, then test.
---

## SEC: security

### SEC-01: The course's "Remember Me" stores the password in plain text
- **Symptom:** in the course (video 37) the email *and password* are written to local storage to refill the login form.
- **Cause:** convenience; anyone with access to the phone's storage or a backup could read the password.
- **Fix:** only the email is remembered (`AppLocalStorage.setRememberedEmail`). Firebase already keeps the session, so the password is never stored on the device.
- **Where:** `lib/core/utils/local_storage/app_local_storage.dart`, `login_form.dart`
- **Verify:** `test/cubits/auth_cubit_test.dart` → "Remember Me stores the email only"
- **Rule:** never store passwords, tokens or personal data in shared_preferences.

### SEC-02: Firestore was in test mode
- **Symptom:** the project's rules were `allow read, write: if request.time < 2026-04-15`, open to anyone, and since that date every request is denied (the app could not work).
- **Cause:** the course starts in test mode and never replaces it with real rules.
- **Fix:** `firestore.rules`: everything denied by default; a user reads and writes only their own profile with checked fields; the catalogue is read-only for customers.
- **Where:** `firestore.rules`, `firebase.json`
- **Verify:** `cd firestore_tests && npm test` (13 tests on the Firestore emulator)
- **Deployed:** published to the yas-martix project from the Firebase console on 2026-12-15 (first version 21:28, addresses and orders 22:21, category validation 2026-12-16 10:17, brand validation 10:39, product validation 11:21, banners, coupons, media, settings and order couponCode 14:36, demo data 17:02; the old test-mode version stays in the console's history).
- **Rule:** rules change only together with a test in `firestore_tests/rules.test.js`.

### SEC-03: Admin access checked only inside the app
- **Symptom:** the course checks `role == admin` in the admin panel's middleware (video 68) only.
- **Cause:** client checks can be skipped by anyone calling Firestore directly.
- **Fix:** the same check lives in the rules (`isAdmin()`), so only an admin can write categories, brands, banners and products.
- **Where:** `firestore.rules`
- **Verify:** rules tests "customers and guests cannot change products", "an admin can change products"

### SEC-04: A customer could write their own `role` field
- **Symptom:** with open rules, a user could save `role: "admin"` in their own document.
- **Fix:** `UserModel` never writes `role`; the rules allow only the profile keys on create and only name/username/phone on update. The admin role is set in the Firebase console.
- **Verify:** rules tests "cannot make themselves admin", "edits profile fields only"

### SEC-05: Order prices come from the phone
- **Symptom:** the order total and item prices are calculated in the app. A modified app could send lower prices.
- **Cause:** checking prices against the catalogue needs server code (Cloud Functions), which needs the paid Blaze plan; the project stays free.
- **Mitigation now:** the rules accept an order only for the signed-in user, with status `pending`, the server's date, 1-50 items, no negative amounts, a discount not above the subtotal, and a total that equals subtotal + shipping + tax - discount. Customers cannot change or delete an order afterwards; only an admin changes its status.
- **Done (APP-34):** the Orders page compares every pending order's prices with the catalogue and flags differences before the admin confirms it; confirming takes the stock in a transaction.
- **Verify:** rules tests in `firestore_tests/rules.test.js` → "orders".

### SEC-06: Console paste added the new rules beside the old ones
- **Symptom:** after pasting the updated rules into the console editor, it had 219 lines instead of 146 (old and new text together). Caught before publishing.
- **Cause:** "select all" did not reach the editor, so the paste was inserted instead of replacing.
- **Fix:** replace the whole editor document in one step, then check that it is identical to `firestore.rules` before pressing Publish.
- **Rule:** never publish rules without comparing the editor's full text with the file.

### SEC-08: An order could give itself a discount, or skip tax and shipping (final audit)
- **Symptom:** The rules only checked that the order's numbers added up. A modified app could send `discount = subtotal` with no promo code (a free order), any made-up code, or tax and shipping of 0.
- **Fix:** The rules now re-check every new order against the store's own data:
  - No code means discount 0.
  - A code must exist, be active, not be expired and meet the minimum order. The discount can't be more than the code gives: `value`% of the subtotal, or `value` for a fixed code.
  - Tax must be the store's `taxRate`% of the subtotal (within a cent).
  - Shipping must be the store's fee, or 0 above the free-shipping amount. Without `settings/store` the defaults apply: 10% tax and 5 shipping.
  - `paymentMethod` must be one of the app's six.
  - The app shows a clear message when the rules refuse an order (`FirestoreOrderRepository.refused`).
- **Still open (SEC-05):** Each line's unit price is not re-checked against the catalogue: rules can't loop over the items, and Cloud Functions need the paid Blaze plan. The admin's price check (APP-34) flags these orders before confirming, and stock only moves on confirm.
- **Verify:** Emulator tests "an order can't give itself a discount, skip tax or shipping", "an expired, switched-off or too-small-order code gives nothing", and "free shipping applies above the store's amount".

### SEC-09: Hidden products and switched-off banners were public
- **Fix:**
  - `products`: read only if `isPublished == true`, or by an admin.
  - `banners`: read only if `active == true`, or by an admin.
  - The app's queries ask for exactly those (`where("isPublished" / "active", isEqualTo: true)`), so they pass the rules.
- **Verify:** Emulator "hidden catalogue", and `firestore_admin_repositories_test.dart` "only published products and switched-on banners are read".

### SEC-10: An unverified account could order
- **Fix:** Order creation needs `request.auth.token.email_verified == true`. The app already sent unverified accounts to the verify screen; now the database enforces it too.
- **Verify:** Emulator "an unverified account can't order".

### SEC-11: Console publish — `String.replace` doubled the rules
- **What happened:** A text edit in the console editor used JavaScript `replace` with a replacement string that contained `$'`. JS treats that as "the rest of the text", so the draft doubled to 24 447 characters. The checksum check caught it and nothing was published. Later, an old version (10:17) was opened by mistake while publishing; again, nothing was published from it.
- **Rule:** Fill the editor with the whole file (or `replace(a, () => b)`), compare length and checksum with `firestore.rules`, and only then find and press Publish.

### SEC-12: Cloudinary unsigned upload preset (open)
- **Risk:** The preset name and cloud name sit in the web app, so anyone can upload pictures to the store's Cloudinary (a storage and credits cost, no data leak). Deleting or overwriting needs the API secret, which is never in the app, and "Disallow public ID" is on.
- **To do in the Cloudinary console** (Settings → Upload → `yas_martix_admin`):
  - Allowed formats: `jpg, jpeg, png, webp`.
  - Max file size: 5 MB.
  - Incoming transformation: `c_limit,w_2000,h_2000`.
  - Folder: `yas-martix`.
- **Fully closing it** needs signed uploads from a server (Cloud Functions on Blaze).

### SEC-13: Personal data shown in full in the admin panel
- **Risk:** Anyone looking at the screen, a screen share or a screenshot saw every customer's email, phone number and street.
- **Fix:** `SensitiveText` and `Masking` (`lib/core/helpers/masking.dart`). The customers table always shows `ya••••@•••.com` and `••••••••678`. Customer and order details show them masked with an eye button to reveal one field when the admin really needs it (to call about an order). Streets are hidden; city and country stay readable. The admin's own email is masked in the header and profile too.
- **Screenshots:** the screenshot tests write a `.json` beside each picture with every email, phone, street or masked value on screen (`test/helpers/privacy_rects.dart`), and `tools/screenshots/build_mostaql_set.py` blurs them. The store's own public contact (support@, privacy@) stays.
- **Verify:** `test/core/masking_test.dart`, `customers_test.dart` "open a customer from the table".

### UI-03: Demo orders all showed "#DEMO-O"
- **Cause:** The number is the first 6 letters of the id, and every demo id starts with `demo-order-`.
- **Fix:** Demo ids show their own number, `#DEMO-001`. Real ids are unchanged.
- **Verify:** `demo_data_test.dart` "every demo order shows its own number".

### TOOL-06: Screenshot fixes
- The first onboarding Lottie carries 27 embedded pictures; the engine needs about 10 s of real time to decode them, so the shot now waits in real time (`_waitForLottie`). On a real phone it shows normally.
- Tests draw shadows as solid black outlines by default; screenshot tests now set `debugDisableShadows = false` inside each test and restore it at the end.
- The admin shots now use the same 12 demo customers, addresses and orders as "Load demo data".
- The phone set covers 34 screens (sign up, verify email, addresses, payment sheet, coupons, notifications, privacy, terms...).

### APP-47: An address was deleted with one tap
- **Fix:** "Delete address?" asks first, with the name and city. Cancel keeps the address.
- **Verify:** `more_flows_test.dart` "addresses: delete asks first; Cancel keeps it".

---

## ENV: build environment

### ENV-03: `flutter pub get` fails on an older Flutter
- **Symptom (Tikno, 2026-12-16):** "shared_preferences 2.5.6 requires SDK version ^3.11.0 ... version solving failed".
- **Cause:** the project is built on Flutter 3.50.3 / Dart 3.14.3. About 30 locked packages (Firebase 7.x, cached_network_image, sqflite, shared_preferences ...) need Dart 3.12+.
- **Fix:** `flutter upgrade` (stable), then `flutter pub get`. `pubspec.yaml` now says `flutter: ">=3.50.0"`, so an old Flutter gets a plain message instead of this one.

### ENV-01: Flutter could not be downloaded
- **Cause:** the workspace network blocked `storage.googleapis.com` (Flutter SDK) and `pub.dev` (packages).
- **Fix:** both hosts were allowed in Claude settings → Capabilities.
- **Also:** build the web version with `--no-web-resources-cdn` so CanvasKit is bundled instead of loaded from Google's CDN.

---

## Template

```markdown
### GROUP-NN: short title
- **Symptom:** what you saw
- **Cause:** why it happened
- **Fix:** what changed
- **Where:** files / commit
- **Verify:** test or command
- **Rule:** how to avoid it next time (optional)
```
