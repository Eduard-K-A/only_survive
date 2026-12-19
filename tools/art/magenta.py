"""Shared magenta-background key for Codex art generated on #FF00FF."""

import numpy as np
from PIL import Image

KEY_HARD = 60  # distance from magenta below which a pixel is background
KEY_SOFT = 140  # distance above which a pixel is fully opaque
TINT_MIN = 10  # red and blue this far above green reads as magenta spill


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
