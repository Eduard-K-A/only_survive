"""Split a generated parts sheet into one trimmed PNG per part.

Usage: python3 -I tools/art/split_parts.py <sheet.png> <out_dir> <prefix> <name1,name2,...>
Parts are ordered row by row (top to bottom, then left to right) and must match the names.
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy.ndimage import find_objects, label

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cutout import alpha_mask  # noqa: E402

MIN_PX = 2000   # smaller blobs are specks, not parts
ROW_TOL = 0.15  # centres closer than this x sheet height share a row
PAD = 6


def main(sheet: str, out_dir: str, prefix: str, names: list[str]) -> None:
    src = Image.open(sheet).convert("RGB")
    alpha = alpha_mask(src)
    lab, _ = label(alpha > 0)
    blobs = [(i, sl) for i, sl in enumerate(find_objects(lab), start=1)
             if sl is not None and (lab[sl] == i).sum() >= MIN_PX]
    blobs.sort(key=lambda b: (b[1][0].start + b[1][0].stop) / 2)
    rows: list[tuple[float, list]] = []
    for b in blobs:
        cy = (b[1][0].start + b[1][0].stop) / 2
        if rows and abs(cy - rows[-1][0]) < ROW_TOL * src.height:
            rows[-1][1].append(b)
        else:
            rows.append((cy, [b]))
    ordered = [b for _, r in rows for b in sorted(r, key=lambda b: b[1][1].start)]
    if len(ordered) != len(names):
        sys.exit(f"found {len(ordered)} parts, expected {len(names)}")
    rgb = np.asarray(src)
    os.makedirs(out_dir, exist_ok=True)
    for name, (i, sl) in zip(names, ordered):
        a = np.where(lab[sl] == i, alpha[sl], 0).astype(np.uint8)
        part = Image.fromarray(np.dstack([rgb[sl], a]), "RGBA")
        out = Image.new("RGBA", (part.width + 2 * PAD, part.height + 2 * PAD), (0, 0, 0, 0))
        out.paste(part, (PAD, PAD))
        out.save(os.path.join(out_dir, f"{prefix}_{name}.png"))
        print(name, out.size)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4].split(","))
