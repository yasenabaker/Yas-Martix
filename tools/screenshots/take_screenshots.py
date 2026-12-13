"""Takes the README screenshots by driving the web build like a real user.

Usage (from the project root):
    flutter build web --release --no-web-resources-cdn
    (cd build/web && python3 -m http.server 8080) &
    pip install playwright
    python3 tools/screenshots/take_screenshots.py --out /tmp/shots --scheme light
    python3 tools/screenshots/take_screenshots.py --out /tmp/shots --scheme dark

Then export the chosen images to screenshots/light and screenshots/dark.
See docs/ISSUES_LOG.md (SHOT-*) for why the helpers below work the way they do.
"""

import argparse
import os
import time

from playwright.sync_api import sync_playwright

BASE_URL = "http://127.0.0.1:8080/#"
VIEWPORT = {"width": 412, "height": 892}


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", required=True)
    parser.add_argument("--scheme", choices=["light", "dark"], default="light")
    parser.add_argument("--chrome", default=os.environ.get("CHROME_PATH"))
    args = parser.parse_args()
    os.makedirs(args.out, exist_ok=True)
    suffix = "" if args.scheme == "light" else "_dark"

    def shot(page, name):
        # SHOT-03: leave the page so no tooltip, hover highlight or scrollbar shows.
        page.mouse.move(400, 450)
        page.mouse.move(1500, 1500)
        time.sleep(1.8)
        page.screenshot(path=f"{args.out}/{name}{suffix}.png")
        print("shot", name, flush=True)

    def enable_semantics(page):
        # Flutter web only exposes text/buttons to the DOM after this click.
        page.evaluate(
            "()=>{const p=document.querySelector('flt-semantics-placeholder');"
            " if(p) p.click();}"
        )
        time.sleep(0.8)

    def tap(page, text, exact=False, nth=0):
        # SHOT-04: a tile's title and subtitle are one semantics node,
        # so tap a unique part of the text (or use exact=False).
        locator = page.get_by_text(text, exact=exact)
        if locator.count() == 0:
            locator = page.get_by_label(text, exact=exact)
        locator.nth(nth).click()
        time.sleep(1.2)

    def type_into_first_textbox(page, text):
        # SHOT-02: fill() does not reach Flutter text fields; focus then type keys.
        page.get_by_role("textbox").first.click()
        time.sleep(0.6)
        page.keyboard.type(text, delay=80)
        time.sleep(0.8)

    def back(page):
        button = page.get_by_label("Back")
        if button.count():
            button.first.click()
        else:
            page.go_back()
        time.sleep(1.2)

    def step(name, action):
        try:
            action()
        except Exception as error:  # keep going so one failure does not stop the run
            print("FAIL", name, repr(error)[:200], flush=True)

    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(
            executable_path=args.chrome,
            args=["--no-sandbox", "--use-gl=swiftshader", "--enable-unsafe-swiftshader"],
        )
        context = browser.new_context(
            viewport=VIEWPORT, device_scale_factor=2, color_scheme=args.scheme
        )
        page = context.new_page()

        # Screens that need no app state can be opened by URL.
        url_screens = [
            ("/login", "login"),
            ("/sign-up", "sign-up"),
            ("/onboarding", "onboarding"),
            ("/verify-email", "verify_email"),
            ("/success", "account_created"),
            ("/user-profile", "profile"),
            ("/add-new-address", "add_address"),
        ]
        for route, name in url_screens:
            page.goto(BASE_URL + route)
            time.sleep(5)
            shot(page, name)

        # Add address: tap Save with an empty form to show the validation.
        enable_semantics(page)
        step("address_validation", lambda: (tap(page, "Save", exact=True), shot(page, "add_address_errors")))

        # Forgot password -> reset password (the reset screen needs the e-mail).
        def forgot_password():
            page.goto(BASE_URL + "/forget-password")
            time.sleep(5)
            enable_semantics(page)
            shot(page, "forgot_password")
            type_into_first_textbox(page, "yassin@yasmartix.com")
            tap(page, "Submit", exact=True)
            shot(page, "reset_password")

        step("forgot_password", forgot_password)

        # Everything else runs in ONE session: reloading the page resets the cubits.
        page.goto(BASE_URL + "/navigation_menu")
        time.sleep(5)
        enable_semantics(page)
        shot(page, "03_home")

        def category():
            tap(page, "Shoes", exact=True)
            shot(page, "05_category_shoes")
            back(page)

        def purchase():
            page.mouse.wheel(0, 400)
            time.sleep(1)
            tap(page, "Air Jordan High Black & Red")
            shot(page, "06_product_details")
            tap(page, "EU 42", exact=True)
            page.mouse.wheel(0, 500)
            time.sleep(1)
            shot(page, "07_product_details_options")
            tap(page, "Add To Cart", exact=True)
            tap(page, "Buy Now", exact=True)
            shot(page, "09_cart")
            tap(page, "Checkout")
            type_into_first_textbox(page, "YAS10")
            tap(page, "Apply", exact=True)
            shot(page, "10_checkout")
            tap(page, "Change", exact=True, nth=0)
            shot(page, "12_payment_methods")
            tap(page, "Visa", exact=True)
            tap(page, "Place Order")
            shot(page, "13_order_success")
            tap(page, "Continue Shopping", exact=True)

        def tabs():
            tap(page, "Store", exact=True)
            shot(page, "14_store")
            tap(page, "Wishlist", exact=True)
            shot(page, "17_wishlist")
            tap(page, "Profile", exact=True)
            shot(page, "18_account")
            tap(page, "In-progress and completed orders")
            shot(page, "19_orders")
            back(page)
            tap(page, "Set shopping delivery address")
            shot(page, "20_addresses")
            back(page)
            tap(page, "Home", exact=True)
            tap(page, "Search in Store")
            page.keyboard.type("nike")
            time.sleep(1.5)
            shot(page, "21_search")

        def lists():
            back(page)  # "tabs" ends on the search screen
            page.mouse.wheel(0, -2000)
            time.sleep(1)
            tap(page, "View All", exact=True)
            shot(page, "all_products")
            back(page)
            tap(page, "Store", exact=True)
            tap(page, "View All", exact=True)
            shot(page, "all_brands")
            tap(page, "4 products")
            shot(page, "brand_products")
            back(page)
            back(page)
            tap(page, "Home", exact=True)

        def reviews():
            page.mouse.wheel(0, 400)
            time.sleep(1)
            tap(page, "Nike Air Max")
            page.mouse.wheel(0, 1500)
            time.sleep(1)
            tap(page, "Reviews (")
            shot(page, "reviews")
            tap(page, "Write a Review", exact=True)
            shot(page, "write_review")
            tap(page, "Post Review", exact=True)
            shot(page, "write_review_errors")
            # Five stars: the stars sit under "Your rating", 48 px apart.
            label = page.get_by_text("Your rating", exact=True).bounding_box()
            page.mouse.click(label["x"] + 4 * 48 + 24, label["y"] + label["height"] + 30)
            time.sleep(0.6)
            # SHOT-07: click the comment box by position (under "Your review").
            box = page.get_by_text("Your review", exact=True).bounding_box()
            page.mouse.click(box["x"] + 150, box["y"] + box["height"] + 50)
            time.sleep(0.6)
            page.keyboard.type("Very comfortable and light. True to size.", delay=40)
            time.sleep(0.8)
            shot(page, "write_review_filled")
            tap(page, "Post Review", exact=True)
            shot(page, "reviews_after_post")
            # One review per user: the button now edits the same review.
            tap(page, "Edit Your Review", exact=True)
            shot(page, "edit_review")
            box = page.get_by_text("Your review", exact=True).bounding_box()
            page.mouse.click(box["x"] + 150, box["y"] + box["height"] + 50)
            # SHOT-09: wait for focus, then clear the old text before typing.
            time.sleep(0.8)
            page.keyboard.press("Control+End")
            for _ in range(80):
                page.keyboard.press("Backspace")
            page.keyboard.type("Still comfortable after two weeks. True to size.", delay=30)
            time.sleep(0.8)
            tap(page, "Update Review", exact=True)
            shot(page, "reviews_after_edit")

        step("category", category)
        step("purchase", purchase)
        step("tabs", tabs)
        step("lists", lists)
        step("reviews", reviews)
        browser.close()


if __name__ == "__main__":
    main()
