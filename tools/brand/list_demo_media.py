"""Regenerates lib/core/data/demo/demo_media.dart from the bundled pictures.

python3 tools/brand/list_demo_media.py
"""
import os
from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
FOLDERS = [
    ("products", "assets/images/products"),
    ("brands", "assets/icons/brands"),
    ("categories", "assets/icons/categories"),
    ("banners", "assets/images/banners"),
    ("users", "assets/images/user/avatars"),
    ("app", "assets/logos"),
]

lines = []
for folder, d in FOLDERS:
    for f in sorted(os.listdir(os.path.join(ROOT, d))):
        if not f.lower().endswith((".png", ".jpg", ".jpeg", ".webp")):
            continue
        if folder == "app" and not f.startswith(("yas_martix", "splash_mark")):
            continue
        p = f"{d}/{f}"
        w, h = Image.open(os.path.join(ROOT, p)).size
        size = os.path.getsize(os.path.join(ROOT, p))
        lines.append(f'    (MediaFolder.{folder}, "{p}", {size}, {w}, {h}),')

out = """// Generated from the bundled pictures (sizes in bytes and pixels).
// Re-run tools/brand/list_demo_media.py if the assets change.
import 'package:yas_martix/core/data/models/media_model.dart';

/// The pictures bundled with the app, offered as demo Media library
/// entries (ids "demo-media-..."), so every folder has pictures to test
/// with without uploading anything.
const List<(MediaFolder, String, int, int, int)> demoMediaFiles = [
""" + "\n".join(lines) + "\n];\n"
open(os.path.join(ROOT, "lib/core/data/demo/demo_media.dart"), "w").write(out)
print(len(lines), "files")
