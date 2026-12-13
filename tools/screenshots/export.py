"""Turn the raw shots from take_screenshots.py into the README images.

Usage:
  python3 tools/screenshots/export.py --light /tmp/shots_light --dark /tmp/shots_dark

The lists below are the single source of truth for which screens appear,
their order and their file names. Add a new screen here and in README.md.
"""

import argparse
import pathlib

from PIL import Image

SIZE = (412, 892)

# (raw shot name, README name), grouped by user journey.
LIGHT = [
    # Getting started
    ("onboarding", "onboarding"),
    ("login", "login"),
    ("sign-up", "sign_up"),
    ("verify_email", "verify_email"),
    ("account_created", "account_created"),
    ("forgot_password", "forgot_password"),
    ("reset_password", "reset_password"),
    # Shopping
    ("03_home", "home"),
    ("14_store", "store"),
    ("05_category_shoes", "category"),
    ("all_products", "all_products"),
    ("all_brands", "all_brands"),
    ("brand_products", "brand_products"),
    ("21_search", "search"),
    ("06_product_details", "product_details"),
    ("07_product_details_options", "product_options"),
    # Reviews
    ("reviews", "reviews"),
    ("write_review_errors", "write_review_errors"),
    ("write_review_filled", "write_review_filled"),
    ("reviews_after_post", "reviews_after_post"),
    ("edit_review", "edit_review"),
    ("reviews_after_edit", "reviews_after_edit"),
    # Cart & checkout
    ("09_cart", "cart"),
    ("10_checkout", "checkout"),
    ("12_payment_methods", "payment_methods"),
    ("13_order_success", "order_success"),
    ("19_orders", "orders"),
    # Account
    ("17_wishlist", "wishlist"),
    ("18_account", "account"),
    ("profile", "profile"),
    ("20_addresses", "addresses"),
    ("add_address_errors", "add_address_errors"),
]

DARK = [
    ("login", "login"),
    ("03_home", "home"),
    ("14_store", "store"),
    ("06_product_details", "product_details"),
    ("reviews_after_edit", "reviews"),
    ("10_checkout", "checkout"),
    ("18_account", "account"),
    ("profile", "profile"),
]

# Raw shots shown side by side in the preview banner.
PREVIEW = ["03_home", "07_product_details_options", "reviews_after_edit", "10_checkout", "19_orders"]


def load(folder: pathlib.Path, name: str, suffix: str) -> Image.Image:
    return Image.open(folder / f"{name}{suffix}.png").convert("RGB").resize(SIZE)


def export(folder, suffix, shots, out):
    out.mkdir(parents=True, exist_ok=True)
    for old in out.glob("*.jpg"):
        old.unlink()
    for index, (raw, name) in enumerate(shots, start=1):
        load(folder, raw, suffix).save(out / f"{index:02d}_{name}.jpg", quality=85)


def preview(folder, suffix, path, background):
    tile_w, tile_h, gap = 300, 650, 20
    banner = Image.new("RGB", (len(PREVIEW) * (tile_w + gap) + gap, tile_h + 2 * gap), background)
    for i, raw in enumerate(PREVIEW):
        tile = load(folder, raw, suffix).resize((tile_w, round(SIZE[1] * tile_w / SIZE[0])))
        banner.paste(tile.crop((0, 0, tile_w, tile_h)), (gap + i * (tile_w + gap), gap))
    banner.save(path, quality=85)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--light", required=True, type=pathlib.Path)
    parser.add_argument("--dark", required=True, type=pathlib.Path)
    parser.add_argument("--out", default="screenshots", type=pathlib.Path)
    args = parser.parse_args()

    export(args.light, "", LIGHT, args.out / "light")
    export(args.dark, "_dark", DARK, args.out / "dark")
    preview(args.light, "", args.out / "preview_light.jpg", (242, 242, 242))
    preview(args.dark, "_dark", args.out / "preview_dark.jpg", (16, 16, 16))
    print(f"{len(LIGHT)} light, {len(DARK)} dark, 2 previews")


if __name__ == "__main__":
    main()
