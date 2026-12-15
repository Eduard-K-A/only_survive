"""Cut a generated asset out of its flat light background and trim it.

Usage: python3 -I tools/art/cutout.py <in.png> <out.png>

Flood-fills from the image border through near-white pixels, so light areas inside the subject
(ivory cloak, bone) stay opaque. Edge pixels get a soft alpha from their distance to white.
"""
import sys
from collections import deque

import numpy as np
from PIL import Image

WHITE_TOL = 38      # max distance from pure white still treated as background
SOFT_TOL = 70       # edge pixels between WHITE_TOL and this get partial alpha
POCKET_TOL = 10    # enclosed regions this close to pure white are background too
POCKET_MIN_PX = 150  # ...if at least this big (small white highlights stay)
PAD = 8             # transparent border kept after trimming


def alpha_mask(src: Image.Image) -> np.ndarray:
    """Full-size alpha (0-255): background 0, subject 255, soft rim."""
    rgb = np.asarray(src.convert("RGB")).astype(np.int16)
    h, w, _ = rgb.shape
    dist = np.abs(255 - rgb).max(axis=2)
    bg = np.zeros((h, w), bool)
    q: deque = deque()
    for x in range(w):
        q.extend(((0, x), (h - 1, x)))
    for y in range(h):
        q.extend(((y, 0), (y, w - 1)))
    while q:
        y, x = q.popleft()
        if bg[y, x] or dist[y, x] > WHITE_TOL:
            continue
        bg[y, x] = True
        if y > 0: q.append((y - 1, x))
        if y < h - 1: q.append((y + 1, x))
        if x > 0: q.append((y, x - 1))
        if x < w - 1: q.append((y, x + 1))
    # enclosed pockets of pure background white (e.g. between a spear and the body)
    from scipy.ndimage import label
    pocket, n = label(~bg & (dist <= POCKET_TOL))
    if n:
        sizes = np.bincount(pocket.ravel())
        big = np.nonzero(sizes >= POCKET_MIN_PX)[0]
        bg |= np.isin(pocket, big[big > 0])
    alpha = np.where(bg, 0, 255).astype(np.float32)
    # soften the rim: subject pixels touching background fade by whiteness
    edge = ~bg & (np.roll(bg, 1, 0) | np.roll(bg, -1, 0) | np.roll(bg, 1, 1) | np.roll(bg, -1, 1))
    soft = np.clip((dist - WHITE_TOL) / (SOFT_TOL - WHITE_TOL), 0, 1) * 255
    alpha[edge] = np.minimum(alpha[edge], soft[edge])
    return alpha.astype(np.uint8)


def cutout(src: Image.Image) -> Image.Image:
    rgb = np.asarray(src.convert("RGB"))
    out = np.dstack([rgb, alpha_mask(src)])
    img = Image.fromarray(out, "RGBA")
    box = img.getbbox()
    img = img.crop(box)
    padded = Image.new("RGBA", (img.width + 2 * PAD, img.height + 2 * PAD), (0, 0, 0, 0))
    padded.paste(img, (PAD, PAD))
    return padded


if __name__ == "__main__":
    cutout(Image.open(sys.argv[1])).save(sys.argv[2])
