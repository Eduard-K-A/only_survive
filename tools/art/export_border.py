"""Cut out and export the arena-border pieces of each biome at game size (art plan 8a).

Each biome has seven pieces drawn on magenta: top and side (left) strips in two versions (a, b)
that alternate along an edge, a bottom strip, and the top-left and bottom-left corners. Strips are
trimmed, scaled to the band depth and overlap their neighbours by SEAM_PX.
"""

import colorsys
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageEnhance
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from magenta import key_magenta  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
BIOMES = {
    "forest": ("art_src/haunted_forest/border", "assets/biomes/haunted_forest"),
    "desert": ("art_src/desert_wasteland/border", "assets/biomes/desert_wasteland"),
    "ruined": ("art_src/ruined_kingdom/border", "assets/biomes/ruined_kingdom"),
    "tundra": ("art_src/frozen_tundra/border", "assets/biomes/frozen_tundra"),
}
TOP_DEPTH_PX = 420  # top and side strips, art depth including the ragged edge
BOTTOM_DEPTH_PX = 300  # lower, so it hides less of the arena
STRIP_LENGTH_PX = 1024  # one repeat along the edge
CORNER_PX = 640
SEAM_PX = 48  # overlap between neighbouring strips; the leading end fades in
ALPHA_SOLID, ALPHA_CLEAR = 200, 40  # after resizing
ALPHA_LOW, ALPHA_HIGH = 0.3, 0.7  # alpha remapped so thin roots get crisp edges
MIN_PIECE_PX = 600  # loose bits smaller than this (at source size) are dropped
ACCENT_HUES = (0.2, 0.55)  # green to teal, as hue 0..1
RUST_HUES = (0.02, 0.12)  # orange; the Ruined Kingdom keeps it to tiny accents
RUST_DESATURATE = 0.35
RUST_BIOMES = ("ruined",)
# The Tundra border is mostly ice and snow: colour and brightness are pulled down so cyan stays
# for XP and the snow stays darker than the hero's cloak (review 2026-12-20).
COLOUR_BY_BIOME = {"tundra": (0.45, 0.88)}
# Side strips whose outer columns differ (one has a dark matte edge): refill them from the rock
# just inside, so side and side_b meet without a line (review 2026-12-20).
OUTER_FILL_PX = {"tundra": 12}
ACCENT_BUDGET = 0.04  # share of opaque pixels allowed to keep full accent colour
ACCENT_DESATURATE = 0.45


def crisp(image: Image.Image) -> Image.Image:
    """Sharpen soft key edges and drop small loose pieces past the ragged edge."""
    a = np.asarray(image).astype(np.float32)
    alpha = np.clip((a[..., 3] / 255 - ALPHA_LOW) / (ALPHA_HIGH - ALPHA_LOW), 0, 1)
    labels, count = ndimage.label(alpha > 0)
    if count > 1:
        sizes = ndimage.sum(np.ones_like(alpha), labels, range(1, count + 1))
        small = np.isin(labels, np.nonzero(sizes < MIN_PIECE_PX)[0] + 1)
        alpha[small] = 0
    a[..., 3] = alpha * 255
    return Image.fromarray(a.astype(np.uint8), "RGBA")


def mute_rust(image: Image.Image) -> Image.Image:
    """Pull orange rust stains on stone towards grey-brown (Ruined Kingdom review)."""
    a = np.asarray(image).astype(np.float32) / 255
    hsv = np.vectorize(colorsys.rgb_to_hsv, otypes=[float, float, float])
    h, s, v = hsv(a[..., 0], a[..., 1], a[..., 2])
    rust = (h >= RUST_HUES[0]) & (h <= RUST_HUES[1]) & (s > 0.35)
    s = np.where(rust, s * RUST_DESATURATE, s)
    rgb = np.vectorize(colorsys.hsv_to_rgb, otypes=[float, float, float])(h, s, v)
    out = np.stack([*rgb, a[..., 3]], axis=-1)
    return Image.fromarray((out * 255).astype(np.uint8), "RGBA")


def limit_accent(image: Image.Image) -> Image.Image:
    """Desaturate green/teal pixels when they exceed the accent budget (bible: accents only)."""
    a = np.asarray(image).astype(np.float32) / 255
    opaque = a[..., 3] > 0.5
    hsv = np.vectorize(colorsys.rgb_to_hsv, otypes=[float, float, float])
    h, s, v = hsv(a[..., 0], a[..., 1], a[..., 2])
    accent = opaque & (h >= ACCENT_HUES[0]) & (h <= ACCENT_HUES[1]) & (s > 0.25)
    if accent.sum() <= ACCENT_BUDGET * opaque.sum():
        return image
    s = np.where(accent, s * ACCENT_DESATURATE, s)
    rgb = np.vectorize(colorsys.hsv_to_rgb, otypes=[float, float, float])(h, s, v)
    out = np.stack([*rgb, a[..., 3]], axis=-1)
    return Image.fromarray((out * 255).astype(np.uint8), "RGBA")


def mute_colour(image: Image.Image, key: str) -> Image.Image:
    """Scale a biome's border saturation and brightness (COLOUR_BY_BIOME); others pass through."""
    if key not in COLOUR_BY_BIOME:
        return image
    colour, brightness = COLOUR_BY_BIOME[key]
    alpha = image.getchannel("A")
    out = ImageEnhance.Brightness(ImageEnhance.Color(image).enhance(colour)).enhance(brightness)
    out.putalpha(alpha)
    return out


def fill_outer(image: Image.Image, px: int) -> Image.Image:
    """Replace the outer `px` columns with the mirrored columns just inside them."""
    a = np.asarray(image).copy()
    a[:, :px] = a[:, px : 2 * px][:, ::-1]
    return Image.fromarray(a, "RGBA")


def trimmed(path: Path) -> Image.Image:
    image = crisp(key_magenta(Image.open(path)))
    bounds = image.getchannel("A").getbbox()
    assert bounds is not None, path
    return image.crop(bounds)


def overlap_ready(strip: Image.Image) -> Image.Image:
    """Feather the leading SEAM_PX columns so strips placed every STRIP_LENGTH_PX overlap.

    Each strip is SEAM_PX longer than its step: its tail lies under the next strip, whose
    feathered head fades in on top, so any two versions blend instead of cutting.
    """
    a = np.asarray(strip).astype(np.float32)
    a[:, :SEAM_PX, 3] *= np.linspace(0.0, 1.0, SEAM_PX, dtype=np.float32)[None, :]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


def harden(image: Image.Image) -> Image.Image:
    """After resizing: alpha above ALPHA_SOLID is solid, below ALPHA_CLEAR is clear."""
    a = np.asarray(image).copy()
    alpha = a[..., 3]
    alpha[alpha >= ALPHA_SOLID] = 255
    alpha[alpha <= ALPHA_CLEAR] = 0
    return Image.fromarray(a, "RGBA")


def strip(path: Path, depth: int, vertical: bool) -> Image.Image:
    image = trimmed(path)
    if vertical:
        image = image.transpose(Image.Transpose.ROTATE_90)
    image = image.resize((STRIP_LENGTH_PX + SEAM_PX, depth), Image.Resampling.LANCZOS)
    image = overlap_ready(harden(image))
    if vertical:
        image = image.transpose(Image.Transpose.ROTATE_270)
    return limit_accent(image)


def main() -> None:
    for key, (src, dst) in BIOMES.items():
        s, d = ROOT / src, ROOT / dst
        for name, depth, vertical in (
            ("top", TOP_DEPTH_PX, False),
            ("top_b", TOP_DEPTH_PX, False),
            ("side", TOP_DEPTH_PX, True),
            ("side_b", TOP_DEPTH_PX, True),
            ("bottom", BOTTOM_DEPTH_PX, False),
        ):
            piece = strip(s / f"bio_{key}_border_{name}_raw.png", depth, vertical)
            # Strips only: the corners keep their one small banner accent.
            if key in RUST_BIOMES:
                piece = mute_rust(piece)
            piece = mute_colour(piece, key)
            if vertical and key in OUTER_FILL_PX:
                piece = fill_outer(piece, OUTER_FILL_PX[key])
            piece.save(d / f"bio_{key}_border_{name}.png")
        for corner in ("corner_top", "corner_bottom"):
            image = trimmed(s / f"bio_{key}_border_{corner}_raw.png")
            image = image.resize((CORNER_PX, CORNER_PX), Image.Resampling.LANCZOS)
            mute_colour(limit_accent(harden(image)), key).save(d / f"bio_{key}_border_{corner}.png")


if __name__ == "__main__":
    main()
