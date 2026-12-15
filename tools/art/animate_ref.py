"""Animate an approved reference image directly (D-074 stickman drives it).

The reference is cut into layers by polygons (in reference pixels), hidden areas behind moving
layers are inpainted, and each animation frame moves the layers around stickman joints.

Usage: python3 -I tools/art/animate_ref.py tools/art/rigs/hero.json <out_dir>
Writes <name>_<anim>_NN.png frames, <name>_<anim>_sheet.png and <name>_<anim>_preview.gif.
"""
import json
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw
from skimage.restoration import inpaint_biharmonic

GROUND = (44, 51, 43, 255)
INPAINT_X_MAX = 518  # reference px: cloak edge behind the lantern; right of it is cleared
HEM_Y = {"leg_l": 712, "leg_r": 690}  # reference px: below this the leg is bare; above it the body draws over the leg
CLEAR = ("leg_l", "leg_r")  # back layers: their area is cut out of the body, not inpainted
PAD = 40  # transparent margin around the reference so motion does not clip


def poly_mask(size: tuple[int, int], pts: list) -> Image.Image:
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).polygon([(x + PAD, y + PAD) for x, y in pts], fill=255)
    return m


def split(ref: Image.Image, layers: dict) -> tuple[Image.Image, dict]:
    """Body = reference minus moving layers, holes inpainted; returns (body, {name: layer})."""
    out = {}
    hole = Image.new("L", ref.size, 0)
    for name, pts in layers.items():
        m = poly_mask(ref.size, pts)
        if name in CLEAR:  # soft edge so the cut never reads as a line
            from PIL import ImageFilter
            m = m.filter(ImageFilter.GaussianBlur(1.5))
        layer = ref.copy()
        a = np.minimum(np.asarray(ref.getchannel("A")), np.asarray(m))
        if name not in CLEAR:  # front layers: erode 1 px and drop blue-tinted fringe pixels
            from scipy.ndimage import minimum_filter
            a = minimum_filter(a, size=3)
            rgb = np.asarray(ref)[:, :, :3].astype(int)
            a = np.where((rgb[:, :, 2] > rgb[:, :, 0] + 8) & (rgb[:, :, 2] >= rgb[:, :, 1]), 0, a).astype(np.uint8)
        layer.putalpha(Image.fromarray(a))
        out[name] = layer
        hole = Image.fromarray(np.maximum(np.asarray(hole), np.asarray(m)))
    # inpaint only where the hole lies inside the body's silhouette
    rgba = np.asarray(ref).astype(np.float64) / 255
    clear = Image.new("L", ref.size, 0)
    for name in CLEAR:
        if name in layers:
            clear = Image.fromarray(np.maximum(np.asarray(clear), np.asarray(poly_mask(ref.size, layers[name]))))
    cl = np.asarray(clear) > 0
    lim = INPAINT_X_MAX + PAD
    cols = np.arange(ref.width)[None, :]
    hole_a = np.asarray(hole) > 0
    cl |= hole_a & (cols >= lim)  # behind the lantern, outside the cloak: transparent
    rows = np.arange(ref.height)[:, None]
    for name in CLEAR:  # above the hem the body keeps its cloth and covers the leg top
        band = np.asarray(poly_mask(ref.size, layers[name])) > 0
        cl &= ~(band & (rows < HEM_Y[name] + PAD))
        hole_a &= ~(band & (rows < HEM_Y[name] + PAD))
    h = hole_a & (rgba[:, :, 3] > 0.5) & ~cl
    ys, xs = np.nonzero(h)
    y0, y1, x0, x1 = ys.min() - 8, ys.max() + 9, xs.min() - 8, xs.max() + 9
    crop = rgba[y0:y1, x0:x1, :3]
    filled = inpaint_biharmonic(crop, h[y0:y1, x0:x1], channel_axis=-1)
    body = rgba.copy()
    body[y0:y1, x0:x1, :3] = filled
    body[cl, 3] = 0  # layers drawn behind the body leave a clean hole
    return Image.fromarray((body * 255).astype(np.uint8), "RGBA"), out


def moved(layer: Image.Image, pivot: tuple, deg: float, dx: float, dy: float) -> Image.Image:
    px, py = pivot[0] + PAD, pivot[1] + PAD
    return layer.rotate(deg, resample=Image.BICUBIC, center=(px, py),
                        translate=(dx, dy))


def despeck(img: Image.Image, min_px: int = 60) -> Image.Image:
    from scipy.ndimage import label
    a = np.asarray(img).copy()
    lab, n = label(a[:, :, 3] > 0)
    if n:
        sizes = np.bincount(lab.ravel())
        small = np.isin(lab, np.nonzero(sizes < min_px)[0]) & (lab > 0)
        a[small, 3] = 0
    return Image.fromarray(a, "RGBA")


def frame(body, layers, rig, pose: dict) -> Image.Image:
    j = rig["joints"]
    bx, by, lean = pose.get("body", (0, 0, 0))
    canvas = Image.new("RGBA", body.size, (0, 0, 0, 0))
    for name in rig["anim"]["back"]:
        deg, dx, dy = pose.get(name, (0, 0, 0))
        canvas.alpha_composite(moved(layers[name], j[rig["anim"]["pivots"][name]], deg, dx, dy))
    sq = pose.get("squash", 0.0)
    b = body
    if sq:
        h = round(body.height * (1 - sq))
        b = Image.new("RGBA", body.size, (0, 0, 0, 0))
        b.alpha_composite(body.resize((body.width, h), Image.LANCZOS), (0, body.height - h))
    canvas.alpha_composite(moved(b, j["pelvis"], lean, bx, by))
    for name in rig["anim"]["front"]:
        deg, dx, dy = pose.get(name, (0, 0, 0))
        canvas.alpha_composite(moved(layers[name], j[rig["anim"]["pivots"][name]],
                                     deg + lean, dx + bx, dy + by))
    return despeck(canvas)


def poses(anim: str, n: int) -> list[dict]:
    out = []
    for i in range(n):
        t = 2 * math.pi * i / n
        if anim == "idle":
            # breathing bob; lantern swings with a quarter-cycle lag (follow-through)
            out.append({"body": (0, 3 * math.sin(t), 0), "squash": 0.01 + 0.01 * math.sin(t),
                        "lantern": (4 * math.sin(t - math.pi / 2), 0, 3 * math.sin(t))})
        else:
            # run: two bobs per cycle, forward lean, legs alternate, lantern swings late
            # contact frames dip 3 px (anticipation); forward leg lifts 4 px
            bob = -6 * abs(math.sin(t)) + 3 * (abs(math.sin(t)) < 0.2)
            out.append({"body": (0, bob, -4),
                        "leg_l": (9 * math.sin(t), 0, -4 * max(0, math.sin(t)) + bob),
                        "leg_r": (-9 * math.sin(t), 0, -4 * max(0, -math.sin(t)) + bob),
                        "lantern": (10 * math.sin(t - math.pi * 0.75), 0, 0)})
    return out


def main(rig_path: str, out_dir: str) -> None:
    rig = json.load(open(rig_path))
    src = Image.open(rig["reference"]).convert("RGBA")
    ref = Image.new("RGBA", (src.width + 2 * PAD, src.height + 2 * PAD), (0, 0, 0, 0))
    ref.alpha_composite(src, (PAD, PAD))
    body, layers = split(ref, rig["anim"]["layers"])
    os.makedirs(out_dir, exist_ok=True)
    name = rig["name"]
    for anim, spec in rig["anim"]["clips"].items():
        frames = [frame(body, layers, rig, p) for p in poses(anim, spec["frames"])]
        for i, f in enumerate(frames):
            f.save(os.path.join(out_dir, f"chr_{name}_{anim}_{i:02d}.png"))
        sheet = Image.new("RGBA", (ref.width * len(frames), ref.height), (0, 0, 0, 0))
        for i, f in enumerate(frames):
            sheet.alpha_composite(f, (i * ref.width, 0))
        sheet.save(os.path.join(out_dir, f"chr_{name}_{anim}_sheet.png"))
        prev = []
        for f in frames:
            g = Image.new("RGBA", ref.size, GROUND)
            g.alpha_composite(f)
            prev.append(g.convert("RGB").resize((ref.width // 2, ref.height // 2), Image.LANCZOS))
        prev[0].save(os.path.join(out_dir, f"chr_{name}_{anim}_preview.gif"), save_all=True,
                     append_images=prev[1:], duration=round(1000 / spec["fps"]), loop=0)
        print(anim, len(frames), "frames")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
