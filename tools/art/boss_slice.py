"""Slice Codex sprite-sheet redraws of the Boss into per-frame redraws.

Usage: python3 -I tools/art/boss_slice.py
For each art_src/boss/redraw/<clip>_strip_raw.png (a cols x rows grid on #FF00FF), every cell's
figure is cut out and pasted on a 1600x1024 magenta canvas (wide, so lunges never clip) as
<clip>_NN_raw.png. One scale per clip (from its upright frame) keeps the whole clip at the
reference size, and every figure keeps
its position in the cell, so the floor and camera of the sheet carry over.
"""
import numpy as np
from PIL import Image

MAGENTA = (255, 0, 255)
TARGET_H = 1000  # upright figure height on the 1024 canvas (matches the reference)
# clip: (cols, rows, upright frame used for the scale, a scale borrowed from another clip, or a
# fixed scale: the heavy hunched walk has no upright frame, so it keeps the scale of its first sheet)
GRIDS = {"walk": (3, 2, 2.128), "charge": (2, 2, "walk"), "slam": (2, 2, 3),
         "phase_change": (3, 2, 0), "death": (4, 2, 0)}
DROP = {"death": [6]}  # near-identical prone frame (review round 2): the dead frame follows impact + settle


def mask(a: np.ndarray) -> np.ndarray:
    r, g, b = a[:, :, 0].astype(int), a[:, :, 1].astype(int), a[:, :, 2].astype(int)
    return ~((np.minimum(r, b) - g > 60) & (r > 150) & (b > 150))


def cells(path: str, cols: int, rows: int) -> list[Image.Image]:
    img = Image.open(path).convert("RGB")
    w, h = img.width // cols, img.height // rows
    return [img.crop((c * w, r * h, (c + 1) * w, (r + 1) * h)) for r in range(rows) for c in range(cols)]


def height(cell: Image.Image) -> int:
    ys = np.nonzero(mask(np.asarray(cell)).any(axis=1))[0]
    return int(ys.max() - ys.min()) if len(ys) else 0


def main() -> None:
    scales: dict[str, float] = {}
    for clip, (cols, rows, up) in GRIDS.items():
        cs = cells(f"art_src/boss/redraw/{clip}_strip_raw.png", cols, rows)
        scales[clip] = (scales[up] if isinstance(up, str) else up if isinstance(up, float)
                        else TARGET_H / height(cs[up]))
        k = scales[clip]
        floor = max(int(np.nonzero(mask(np.asarray(c)).any(axis=1))[0].max()) for c in cs)
        cs = [c for i, c in enumerate(cs) if i not in DROP.get(clip, [])]
        for i, c in enumerate(cs):
            a = np.asarray(c).copy()
            m = mask(a)
            # keep only this figure: drop specks of neighbours that cross the cell edge
            from scipy.ndimage import label
            lab, n = label(m)
            if n > 1:
                sizes = np.bincount(lab.ravel())
                sizes[0] = 0
                a[~np.isin(lab, np.nonzero(sizes > 0.02 * sizes.max())[0])] = MAGENTA
            fig = Image.fromarray(a).resize((round(c.width * k), round(c.height * k)), Image.LANCZOS)
            # scaling blends the magenta into dark edges as a violet tint (purple = Elite in the
            # bible): grade those pixels to their gray value, leave the pure background alone
            f = np.asarray(fig).astype(int)
            r, g, b = f[:, :, 0], f[:, :, 1], f[:, :, 2]
            tint = (np.minimum(r, b) - g > 12) & (b > 0.75 * r) & ~((r > 200) & (b > 200) & (g < 90))
            f[tint] = np.stack([g[tint]] * 3, axis=1)
            fig = Image.fromarray(f.astype(np.uint8))
            canvas = Image.new("RGB", (1600, 1024), MAGENTA)
            # cell floor -> y 990, cell centre -> x 800
            canvas.paste(fig, (800 - fig.width // 2, 990 - round(floor * k)))
            canvas.save(f"art_src/boss/redraw/{clip}_{i:02d}_raw.png")
        print(clip, len(cs), "frames, scale", round(k, 3))


if __name__ == "__main__":
    main()
