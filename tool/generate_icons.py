"""Writes every Android and iOS app icon size from assets/branding/icon_source.png.

    python3 tool/generate_icons.py      (needs Pillow and numpy)

The source is a gold-framed rounded square on black. Three versions are made:
  * square: black corners filled with the frame's gold, because iOS and the
    Play Store round the corners themselves;
  * legacy: transparent corners, for Android 7;
  * adaptive: no frame, scenery mirrored outwards, because each launcher cuts
    its own shape (often a circle) and would slice through the frame.
"""

import json
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"
IOS = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
BRANDING = ROOT / "assets/branding"

SIZE = 1254
MID = SIZE / 2
# Reach from the centre (sideways, up, down), then top and bottom corner radius.
OUTER = 626, 626, 626, 253, 292  # outside edge of the gold frame
INNER = 588, 588, 580, 232, 275  # scenery just inside the frame

# How far in from the edge the scenery may be mirrored, in source pixels:
# short of the loose nut above, the bolt plates below and the title beside.
MIRROR_TOP, MIRROR_BOTTOM, MIRROR_SIDE = 2, 10, 45

# Of the 108dp adaptive canvas, launchers show at most the middle 72dp.
ART_DP = 67.0


def rounded_square(x, y, shape):
    """Signed distance to a centred rounded square, and its outward normal."""
    side, up, down, top_radius, bottom_radius = shape
    radius = np.where(y < 0, top_radius, bottom_radius)
    qx = np.abs(x) - (side - radius)
    qy = np.abs(y) - (np.where(y < 0, up, down) - radius)
    cx, cy = np.maximum(qx, 0), np.maximum(qy, 0)
    length = np.hypot(cx, cy)
    corner = length > 0
    safe = np.where(corner, length, 1)
    nx = np.where(corner, cx / safe, qx >= qy) * np.sign(x)
    ny = np.where(corner, cy / safe, qx < qy) * np.sign(y)
    return length + np.minimum(np.maximum(qx, qy), 0) - radius, nx, ny


def sample(art, x, y):
    """Bilinear lookup at coordinates measured from the centre."""
    x = np.clip(x + MID - 0.5, 0, SIZE - 1.001)
    y = np.clip(y + MID - 0.5, 0, SIZE - 1.001)
    x0, y0 = x.astype(int), y.astype(int)
    fx, fy = (x - x0)[..., None], (y - y0)[..., None]
    top = art[y0, x0] * (1 - fx) + art[y0, x0 + 1] * fx
    bottom = art[y0 + 1, x0] * (1 - fx) + art[y0 + 1, x0 + 1] * fx
    return top * (1 - fy) + bottom * fy


def grid(size, half_extent):
    axis = ((np.arange(size) + 0.5) / size * 2 - 1) * half_extent
    return np.meshgrid(axis, axis)


def image(pixels):
    return Image.fromarray(np.clip(pixels + 0.5, 0, 255).astype(np.uint8))


def save(img, path, size):
    img.resize((size, size), Image.LANCZOS).save(path, optimize=True)


def main():
    source = Image.open(BRANDING / "icon_source.png").convert("RGB")
    assert source.size == (SIZE, SIZE), "frame geometry assumes 1254x1254"
    art = np.asarray(source).astype(float)

    x, y = grid(SIZE, MID)
    d, nx, ny = rounded_square(x, y, OUTER)

    # Pull everything beyond the frame's edge back to the middle of the gold.
    pull = np.maximum(d + 14, 0)
    square = image(sample(art, x - nx * pull, y - ny * pull))

    alpha = np.clip(0.5 - (d + 2), 0, 1) * 255
    legacy = image(np.dstack([art, alpha]))

    x, y = grid(1728, MID * 108 / ART_DP)
    d, nx, ny = rounded_square(x, y, INNER)
    d = np.maximum(d, 0)
    limit = nx**2 * MIRROR_SIDE + ny**2 * np.where(
        y < 0, MIRROR_TOP, MIRROR_BOTTOM)
    back = d + limit * (1 - np.exp(-d / limit.clip(1)))
    adaptive = image(sample(art, x - nx * back, y - ny * back))

    save(square, BRANDING / "icon_1024.png", 1024)
    save(square, BRANDING / "play_store_512.png", 512)
    for entry in json.loads((IOS / "Contents.json").read_text())["images"]:
        points = float(entry["size"].split("x")[0])
        save(square, IOS / entry["filename"],
             round(points * int(entry["scale"][0])))

    behind = Image.new("RGB", (8, 8), (74, 20, 160))
    for density, k in [("mdpi", 1), ("hdpi", 1.5), ("xhdpi", 2),
                       ("xxhdpi", 3), ("xxxhdpi", 4)]:
        folder = RES / f"mipmap-{density}"
        save(legacy, folder / "ic_launcher.png", round(48 * k))
        save(adaptive, folder / "ic_launcher_foreground.png", round(108 * k))
        save(behind, folder / "ic_launcher_background.png", round(108 * k))


if __name__ == "__main__":
    main()
