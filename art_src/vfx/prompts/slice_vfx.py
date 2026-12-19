"""Slice the VFX sheets into clip frames (art_src/vfx/anim/vfx_<clip>_NN.png) plus GIF previews.

Magenta is keyed (with an anti-aliased fringe pass); RGB under transparency is ink black so
scaling never bleeds magenta. Each clip's frames share one canvas: the union of the content boxes
relative to their cells, so the effect stays registered between frames.
Usage: python3 -I art_src/vfx/prompts/slice_vfx.py
"""
import numpy as np
from PIL import Image
from scipy.ndimage import binary_dilation, label

RAW = "art_src/vfx/raw"
OUT = "art_src/vfx/anim"
# sheet, cols, rows, {clip: (row, first col, frame count)}
SHEETS = [
    ("vfx_bolt_sheet_raw.png", 4, 3, {"bolt_fly": (0, 0, 4), "bolt_muzzle": (1, 0, 3)}),
    ("vfx_impact_sheet_raw.png", 5, 1, {"bolt_impact": (0, 0, 5)}),
    ("vfx_a_sheet_raw.png", 6, 3, {"hit_spark": (0, 0, 4), "death_dust": (1, 0, 6), "heal": (2, 0, 6)}),
    ("vfx_b_sheet_raw.png", 8, 2, {"level_up": (0, 0, 8), "rare_sparkle": (1, 0, 6)}),
    ("vfx_c_sheet_raw.png", 8, 3, {"biome_wipe": (0, 0, 8), "elite_warn": (1, 0, 4), "boss_warn": (2, 0, 4)}),
]
PAD = 8
# Loops whose frames must keep one length: scaled to the longest, tip (right edge) fixed.
MATCH_WIDTH = {"bolt_fly"}


def key(im: Image.Image) -> Image.Image:
    a = np.asarray(im.convert("RGB")).astype(int)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    bg = (r > 150) & (b > 150) & (g < 150)
    bg |= binary_dilation(bg, iterations=3) & (np.minimum(r, b) - g > 60)
    out = np.dstack([a, np.where(bg, 0, 255)]).astype(np.uint8)
    out[bg, :3] = (23, 23, 25)
    # drop specks under 0.3% of the largest piece
    lab, n = label(~bg)
    if n > 1:
        sizes = np.bincount(lab.ravel())[1:]
        small = np.isin(lab, 1 + np.flatnonzero(sizes < sizes.max() * 0.003))
        out[small, 3] = 0
    return Image.fromarray(out, "RGBA")


def match_width(cells: list) -> list:
    boxes = [c.getbbox() for c in cells]
    w = max(b[2] - b[0] for b in boxes)
    right = max(b[2] for b in boxes)
    out = []
    for c, b in zip(cells, boxes):
        part = c.crop(b)
        k = w / part.width
        part = part.resize((w, round(part.height * k)), Image.LANCZOS)
        cy = (b[1] + b[3]) // 2
        n = Image.new("RGBA", c.size, (23, 23, 25, 0))
        n.alpha_composite(part, (right - w, max(0, cy - part.height // 2)))
        out.append(n)
    return out


def main() -> None:
    import os
    os.makedirs(OUT, exist_ok=True)
    for sheet, cols, rows, clips in SHEETS:
        im = Image.open(f"{RAW}/{sheet}")
        cw, ch = im.width / cols, im.height / rows
        for clip, (row, c0, n) in clips.items():
            cells = []
            for i in range(n):
                x0, y0 = round((c0 + i) * cw), round(row * ch)
                cells.append(key(im.crop((x0, y0, round(x0 + cw), round(y0 + ch)))))
            if clip in MATCH_WIDTH:
                cells = match_width(cells)
            boxes = [c.getbbox() for c in cells if c.getbbox()]
            box = (min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes))
            frames = []
            for i, c in enumerate(cells):
                f = c.crop(box)
                canvas = Image.new("RGBA", (f.width + 2 * PAD, f.height + 2 * PAD), (23, 23, 25, 0))
                canvas.alpha_composite(f, (PAD, PAD))
                canvas.save(f"{OUT}/vfx_{clip}_{i:02d}.png")
                frames.append(canvas)
            bgc = Image.new("RGBA", frames[0].size, (40, 52, 46, 255))
            gif = [Image.alpha_composite(bgc, f).convert("RGB") for f in frames]
            gif[0].save(f"{OUT}/vfx_{clip}_preview.gif", save_all=True, append_images=gif[1:], duration=83, loop=0)
            print(clip, n, frames[0].size)


if __name__ == "__main__":
    main()
