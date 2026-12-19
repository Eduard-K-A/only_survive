"""Cut out and export the Desert Wasteland kit at game size for review.

Props and the scatter decal are generated on a flat magenta background; the key keeps every pixel
that is clearly not magenta and fades the rim, then removes the magenta cast from edge pixels.
"""

from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art_src/desert_wasteland/raw"
OUTPUT = ROOT / "assets/biomes/desert_wasteland"
PAD = 4
KEY_HARD = 60  # distance from magenta below which a pixel is background
KEY_SOFT = 140  # distance above which a pixel is fully opaque
TINT_MIN = 10  # red and blue this far above green reads as magenta spill
GROUND_PX = 1024
GROUND_BLUR_PX = 60  # base wash for the low-contrast blend
GROUND_DETAIL = 0.5  # share of crack detail kept over the wash
SCATTER_PX = 420
SCATTER_ALPHA = 0.35
SCATTER_TINT = (138, 122, 102)  # bone and pebbles pulled to a dull sand tone, not pickup white
SCATTER_TINT_MIX = 0.6
RIDGES_PX = 420
RIDGES_ALPHA = 0.5
SAND_SHADOW = (94, 65, 46)  # #5E412E
SAND_LIGHT = (138, 100, 71)  # #8A6447
SAND_FADE_PX = 40  # at source size
SAND_GREEN = 84.0  # green of Earth Brown #79543C, full sand cover
PROPS = {
    "obelisk": 256,
    "rib_arch": 256,
    "skull": 256,
    "spine": 256,
    "column": 184,
    "idol": 256,
    "slabs": 256,
    "thorn_tree": 208,
}


def key_magenta(image: Image.Image) -> Image.Image:
    rgb = np.asarray(image.convert("RGB")).astype(np.float32)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    dist = np.sqrt((255 - r) ** 2 + g**2 + (255 - b) ** 2)
    alpha = np.clip((dist - KEY_HARD) / (KEY_SOFT - KEY_HARD), 0.0, 1.0)
    # Defringe: magenta is high red and blue with low green, so pull red/blue down to green
    # in proportion to how much of the background shows through.
    spill = 1.0 - alpha
    excess = np.minimum(r, b) - g
    fix = np.clip(excess, 0, None) * spill
    # Shadows blended with the background keep a purple cast even when opaque; the kit has no
    # real purple, so any pixel that is clearly magenta-tinted is turned grey.
    tinted = excess > TINT_MIN
    fix = np.where(tinted, np.clip(excess, 0, None), fix)
    out = np.stack([r - fix, g, b - fix, alpha * 255], axis=-1)
    out[alpha == 0, :3] = 0
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")


def fit(image: Image.Image, max_px: int) -> Image.Image:
    bounds = image.getchannel("A").getbbox()
    assert bounds is not None
    image = image.crop(bounds)
    content = max_px - PAD * 2
    size = tuple(max(1, round(a * content / max(image.size))) for a in image.size)
    image = image.resize(size, Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (size[0] + PAD * 2, size[1] + PAD * 2))
    canvas.alpha_composite(image, (PAD, PAD))
    return canvas


def key_sand(image: Image.Image) -> Image.Image:
    """Matte for a soft sand patch that fades into magenta.

    Magenta has no green, so the green channel measures how much sand covers each pixel; the
    sand colour is then recovered from observed = a * sand + (1 - a) * magenta.
    """
    rgb = np.asarray(image.convert("RGB")).astype(np.float32)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    alpha = np.clip(g / SAND_GREEN, 0.0, 1.0)
    safe = np.where(alpha > 0, alpha, 1.0)
    out = np.stack(
        [(r - (1 - alpha) * 255) / safe, g / safe, (b - (1 - alpha) * 255) / safe, alpha * 255],
        axis=-1,
    )
    # Recolour by brightness onto an Earth Brown ramp, so no green or yellow cast survives.
    light = out[..., :3].mean(axis=2, keepdims=True)
    t = np.clip((light - light[alpha > 0.5].min()) / (np.ptp(light[alpha > 0.5]) + 1e-6), 0, 1)
    out[..., :3] = np.array(SAND_SHADOW) * (1 - t) + np.array(SAND_LIGHT) * t
    # Fade the outer band so the patch has no visible rectangle.
    h, w = alpha.shape
    yy, xx = np.mgrid[0:h, 0:w]
    edge = np.minimum.reduce([xx, yy, w - 1 - xx, h - 1 - yy]).astype(np.float32)
    out[..., 3] *= np.clip(edge / SAND_FADE_PX, 0, 1)
    out[alpha == 0, :3] = 0
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")


def decal(image: Image.Image, width: int, opacity: float) -> Image.Image:
    bounds = image.getchannel("A").getbbox()
    assert bounds is not None
    image = image.crop(bounds)
    image = image.resize((width, round(image.height * width / image.width)), Image.Resampling.LANCZOS)
    image.putalpha(image.getchannel("A").point(lambda v: round(v * opacity)))
    return image


def soften(tile: Image.Image) -> Image.Image:
    """Lower crack and pebble contrast so the 1024 px repeat does not read as a grid.

    Blurs a 3x3 wrap of the tile and keeps the centre, so the result still tiles.
    """
    size = tile.width
    wrap = Image.new("RGB", (size * 3, size * 3))
    for y in range(3):
        for x in range(3):
            wrap.paste(tile, (x * size, y * size))
    base = wrap.filter(ImageFilter.GaussianBlur(GROUND_BLUR_PX)).crop((size, size, size * 2, size * 2))
    detail = wrap.filter(ImageFilter.GaussianBlur(1)).crop((size, size, size * 2, size * 2))
    return Image.blend(base, detail, GROUND_DETAIL)


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    ground = Image.open(SOURCE / "bio_desert_ground_raw.png").convert("RGB")
    ground = ground.resize((GROUND_PX, GROUND_PX), Image.Resampling.LANCZOS)
    ground = soften(ground)
    ground.save(OUTPUT / "bio_desert_ground.png")
    scatter = key_magenta(Image.open(SOURCE / "bio_desert_ground_scatter_raw.png"))
    bounds = scatter.getchannel("A").getbbox()
    assert bounds is not None
    scatter = scatter.crop(bounds)
    height = round(scatter.height * SCATTER_PX / scatter.width)
    scatter = scatter.resize((SCATTER_PX, height), Image.Resampling.LANCZOS)
    scatter.putalpha(scatter.getchannel("A").point(lambda v: round(v * SCATTER_ALPHA)))
    tint = Image.new("RGBA", scatter.size, SCATTER_TINT + (255,))
    tinted = Image.blend(scatter, tint, SCATTER_TINT_MIX)
    tinted.putalpha(scatter.getchannel("A"))
    tinted.save(OUTPUT / "bio_desert_ground_scatter.png")
    decal(key_sand(Image.open(SOURCE / "bio_desert_ground_ridges_raw.png")), RIDGES_PX, RIDGES_ALPHA).save(
        OUTPUT / "bio_desert_ground_ridges.png"
    )
    for name, max_px in PROPS.items():
        prop = key_magenta(Image.open(SOURCE / f"bio_desert_prop_{name}_raw.png"))
        fit(prop, max_px).save(OUTPUT / f"bio_desert_prop_{name}.png")


if __name__ == "__main__":
    main()
