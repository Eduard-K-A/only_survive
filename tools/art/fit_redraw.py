"""Fit a redrawn key frame (flat #FF00FF background) into an animation frame canvas.

Usage: python3 -I tools/art/fit_redraw.py raw.png like.png out.png scale floor_y [squash]
Keys out magenta, removes spill on soft edges, scales, centres on like.png's figure and puts the
lowest point on floor_y (frame px). Optional squash (e.g. 0.04) for a settle variant."""
import sys
import numpy as np
from PIL import Image


def key(img: Image.Image) -> Image.Image:
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    d = np.sqrt((a[:, :, 0] - 255) ** 2 + a[:, :, 1] ** 2 + (a[:, :, 2] - 255) ** 2)
    alpha = np.clip((d - 60) / 90, 0, 1)
    soft = alpha < 1
    g = a[:, :, 1]
    a[:, :, 0] = np.where(soft, np.minimum(a[:, :, 0], g + 10), a[:, :, 0])
    a[:, :, 2] = np.where(soft, np.minimum(a[:, :, 2], g + 10), a[:, :, 2])
    from scipy.ndimage import binary_erosion
    rim = ~binary_erosion(alpha > 0.5, iterations=8)  # band along the outline (eyes are far inside)
    # magenta-hued pixels anywhere (seams between chunks); purple accents have blue above red, so stay
    hue = (a[:, :, 0] > g + 40) & (a[:, :, 2] > g + 40) & (a[:, :, 0] >= a[:, :, 2] - 10)
    spill = (rim & (a[:, :, 0] > g + 15) & (a[:, :, 2] > g + 15)) | hue
    a[:, :, 0] = np.where(spill, g, a[:, :, 0])
    a[:, :, 2] = np.where(spill, g, a[:, :, 2])
    out = np.dstack([a, alpha * 255]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def fit(
    raw: str,
    ref: Image.Image,
    scale: float,
    floor: int,
    squash: float = 0.0,
    anchor_x: float | None = None,
    centre_x: float | None = None,
) -> Image.Image:
    """anchor_x: raw-image x placed at the centre of `ref`, so a chain of redraws drawn with one
    camera keeps its positions; without it each figure is centred on its own width.
    centre_x: canvas x for anchor_x instead of the centre of `ref`'s opaque box (a fixed point,
    so a redrawn loop keeps its torso still)."""
    fig = key(Image.open(raw))
    box = fig.getbbox()
    fig = fig.crop(box)
    w, h = round(fig.width * scale * (1 + squash)), round(fig.height * scale * (1 - squash))
    fig = fig.resize((w, h), Image.LANCZOS)
    x0, _, x1, _ = ref.getbbox()
    canvas = Image.new("RGBA", ref.size, (0, 0, 0, 0))
    sx = w / max(1, box[2] - box[0])
    centre = (x0 + x1) / 2 if centre_x is None else centre_x
    x = round(centre - w / 2) if anchor_x is None else round(centre - (anchor_x - box[0]) * sx)
    if centre_x is None:
        x = min(max(x, 12), ref.width - w - 12)  # keep a 12 px margin
    else:  # a pinned loop must not shift: trim what overflows the canvas instead
        left, right = max(0, -x), max(0, x + w - ref.width)
        fig = fig.crop((left, 0, w - right, h))
        x += left
    canvas.alpha_composite(fig, (x, floor - h))
    return canvas


def main() -> None:
    raw, like, out, scale, floor = sys.argv[1], sys.argv[2], sys.argv[3], float(sys.argv[4]), int(sys.argv[5])
    squash = float(sys.argv[6]) if len(sys.argv) > 6 else 0.0
    fit(raw, Image.open(like), scale, floor, squash).save(out)


if __name__ == "__main__":
    main()
