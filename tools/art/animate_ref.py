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
CLEAR_ABOVE = {"head": 315}  # reference px: the hood has nothing behind it above the scarf
DRAPE_OUTER_X = 130  # reference px: left of this the drape is the silhouette edge
PAD = 230  # transparent margin around the reference so motion does not clip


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
        if name == "lantern":  # erode 1 px and drop blue-tinted fringe pixels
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
    for name, y_max in CLEAR_ABOVE.items():  # nothing lies behind this part above y_max: cut, don't fill
        if name in layers:
            band = np.asarray(poly_mask(ref.size, layers[name])) > 0
            cl |= band & (rows < y_max + PAD)
    if "drape" in layers:  # outer cloak edge has nothing behind it: cut, so a swung drape leaves no strip
        cl |= (np.asarray(poly_mask(ref.size, layers["drape"])) > 0) & (cols < DRAPE_OUTER_X + PAD)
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


def despeck(img: Image.Image, min_px: int = 400) -> Image.Image:
    from scipy.ndimage import label
    a = np.asarray(img).copy()
    lab, n = label(a[:, :, 3] > 0)
    if n:
        sizes = np.bincount(lab.ravel())
        small = np.isin(lab, np.nonzero(sizes < min_px)[0]) & (lab > 0)
        a[small, 3] = 0
    return Image.fromarray(a, "RGBA")


def rot_point(p: tuple, c: tuple, deg: float) -> tuple:
    """Where point p lands when the image is rotated by deg (PIL, counter-clockwise) about c."""
    r = math.radians(deg)
    dx, dy = p[0] - c[0], p[1] - c[1]
    return (c[0] + dx * math.cos(r) + dy * math.sin(r), c[1] - dx * math.sin(r) + dy * math.cos(r))


def frame(body, layers, rig, pose: dict) -> Image.Image:
    """Compose one frame. Each layer: own (deg, dx, dy) about its pivot, then the body transform
    (lean about the pelvis + bx, by). The lantern rides on the hand of the arm layer."""
    j = rig["joints"]
    piv = rig["anim"]["pivots"]
    bx, by, lean = pose.get("body", (0, 0, 0))
    carry = pose.get("carry", False)

    def place(img, name):
        deg, dx, dy = pose.get(name, (0, 0, 0))
        own = moved(img, j[piv[name]], deg, dx, dy) if (deg or dx or dy) else img
        return moved(own, j["pelvis"], lean, bx, by)

    canvas = Image.new("RGBA", body.size, (0, 0, 0, 0))
    for name in rig["anim"]["back"]:
        deg, dx, dy = pose.get(name, (0, 0, 0))
        img = moved(layers[name], j[piv[name]], deg, dx, dy)
        canvas.alpha_composite(moved(img, j["pelvis"], lean, bx, by) if carry else img)
    canvas.alpha_composite(moved(body, j["pelvis"], lean, bx, by))
    for name in rig["anim"]["front"]:
        if name == "lantern":
            a_deg, a_dx, a_dy = pose.get("arm", (0, 0, 0))
            hand = rot_point(j["hand_r"], j[piv["arm"]], a_deg)
            ox, oy = hand[0] - j["hand_r"][0] + a_dx, hand[1] - j["hand_r"][1] + a_dy
            deg, dx, dy = pose.get("lantern", (0, 0, 0))
            img = moved(layers[name], j[piv[name]], deg, dx + ox, dy + oy)
            img = brighten(img, pose.get("bright", 0.0))
            if pose.get("lantern_free"):  # dropped: no longer carried by hand or body
                canvas.alpha_composite(brighten(moved(layers[name], j[piv[name]], deg, dx, dy),
                                                pose.get("bright", 0.0)))
            else:
                canvas.alpha_composite(moved(img, j["pelvis"], lean, bx, by))
        else:
            canvas.alpha_composite(place(layers[name], name))
    # squash / spread of the whole figure about the ground point under the pelvis
    sq, sp = pose.get("squash", 0.0), pose.get("spread", 0.0)
    if sq or sp:
        gx = j["pelvis"][0] + PAD + bx
        gy = max(j["foot_l"][1], j["foot_r"][1]) + PAD + by
        w, h = round(canvas.width * (1 + sp)), round(canvas.height * (1 - sq))
        scaled = canvas.resize((w, h), Image.LANCZOS)
        canvas = Image.new("RGBA", body.size, (0, 0, 0, 0))
        canvas.alpha_composite(scaled, (round(gx - gx * (1 + sp)), round(gy - gy * (1 - sq))))
    flash = pose.get("flash", 0.0)  # hit flash: lighten fills toward white, keep dark ink lines
    if flash:
        arr = np.asarray(canvas).astype(np.float32)
        lum = arr[:, :, :3].mean(axis=2)
        from scipy.ndimage import minimum_filter
        inner = minimum_filter(arr[:, :, 3], size=5) > 250
        k = (flash * np.clip((lum - 70) / 60, 0, 1) * inner)[:, :, None]
        arr[:, :, :3] = arr[:, :, :3] * (1 - k) + np.array([250, 247, 239]) * k
        canvas = Image.fromarray(arr.astype(np.uint8), "RGBA")
    fade = pose.get("alpha", 1.0)
    if fade < 1:
        canvas.putalpha(canvas.getchannel("A").point(lambda v: int(v * fade)))
    arr = np.asarray(canvas).copy()  # no blue on the hero (bible): drop blue-dominant specks
    c = arr[:, :, :3].astype(int)
    arr[(c[:, :, 2] > c[:, :, 0] + 20) & (c[:, :, 2] > c[:, :, 1] + 10), 3] = 0
    return despeck(Image.fromarray(arr, "RGBA"))


def brighten(img: Image.Image, amount: float) -> Image.Image:
    """Lantern inner light: positive pushes lit pixels toward pale gold, negative dims (no outer glow)."""
    if not amount:
        return img
    arr = np.asarray(img).astype(np.float32)
    if amount > 0:
        lit = np.clip((arr[:, :, 0] - 150) / 100, 0, 1)[:, :, None] * amount
        arr[:, :, :3] = arr[:, :, :3] * (1 - lit) + np.array([255, 236, 170]) * lit
    else:
        arr[:, :, :3] *= 1 + amount
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def poses(anim: str, n: int) -> list[dict]:
    out = []
    for i in range(n):
        t = 2 * math.pi * i / n
        s1 = math.sin(t)
        if anim == "idle":
            # breath; head and drape trail the body by a quarter cycle; lantern lags
            out.append({"body": (0, 3 * s1, 0), "squash": 0.01 + 0.01 * s1,
                        "head": (1.5 * math.sin(t - 1.2), 0, 1.5 * math.sin(t - 1.0)),
                        "drape": (1.5 * math.sin(t - 1.6), 0, 0),
                        "arm": (1.5 * math.sin(t - 0.6), 0, 0),
                        "lantern": (4 * math.sin(t - math.pi / 2), 0, 0)})
        elif anim == "hub_idle":
            out.append({"body": (0, 2 * s1, 0), "squash": 0.006 + 0.006 * s1,
                        "head": (1 * math.sin(t - 1.2), 0, 1 * math.sin(t - 1.0)),
                        "drape": (1 * math.sin(t - 1.6), 0, 0),
                        "lantern": (3 * math.sin(t - math.pi / 2), 0, 0),
                        "bright": 0.15 + 0.1 * s1})
        elif anim == "attack":
            # wind-up: pull back, arm raises the lantern; release: lunge, arm thrusts, lantern blazes
            seq = [{"body": (-6, 2, 4), "arm": (18, 0, 0), "lantern": (-14, 0, 0), "head": (2, -1, 0),
                    "drape": (3, 0, 0), "squash": 0.03, "bright": 0.3},
                   {"body": (-12, 4, 8), "arm": (34, 0, 0), "lantern": (-26, 0, 0), "head": (4, -2, 0),
                    "drape": (5, 0, 0), "squash": 0.05, "bright": 0.6},
                   {"body": (14, -6, -9), "arm": (-18, 0, 0), "lantern": (8, 0, 0), "head": (-4, 3, 0),
                    "drape": (-4, 0, 0), "squash": -0.07, "bright": 1.0},
                   {"body": (12, -5, -8), "arm": (-16, 0, 0), "lantern": (14, 0, 0), "head": (-3, 2, 0),
                    "drape": (-7, 0, 0), "squash": -0.05, "bright": 0.8},
                   {"body": (3, 0, -1), "arm": (-3, 0, 0), "lantern": (4, 0, 0), "drape": (-3, 0, 0),
                    "bright": 0.2}]
            out.append(seq[i])
        elif anim == "hit":
            seq = [{"body": (-10, 0, 6), "head": (4, -2, 0), "arm": (8, 0, 0), "lantern": (-10, 0, 0),
                    "drape": (4, 0, 0), "flash": 0.9, "squash": 0.03, "carry": True},
                   {"body": (-16, 2, 11), "head": (8, -4, 0), "arm": (12, 0, 0), "lantern": (-6, 0, 0),
                    "drape": (8, 0, 0), "squash": 0.07, "carry": True},
                   {"body": (-4, 0, 2), "head": (-2, 1, 0), "arm": (2, 0, 0), "lantern": (8, 0, 0),
                    "drape": (-2, 0, 0), "squash": -0.02, "carry": True}]
            out.append(seq[i])
        elif anim == "death":
            # 0 stagger, 1-2 knees buckle, 3-4 topple back, 5 impact squash, 6-7 settle (game fades)
            seq = [{"body": (-8, 0, 6), "head": (5, -2, 0), "arm": (12, 0, 0), "lantern": (-10, 0, 0),
                    "flash": 0.3},
                   {"body": (-6, 28, 4), "squash": 0.08, "head": (4, 0, 0), "arm": (-10, 0, 0),
                    "lantern": (10, 0, 0), "drape": (4, 0, 0), "leg_l": (12, 0, 0), "leg_r": (-12, 0, 0)},
                   {"body": (-4, 55, 8), "squash": 0.14, "head": (-3, 0, 0), "arm": (-30, 0, 0),
                    "lantern": (15, 20, 60), "lantern_free": True, "drape": (6, 0, 0), "leg_l": (22, 0, 0),
                    "leg_r": (-22, 0, 0), "bright": -0.2},
                   {"body": (50, 30, 35), "carry": True, "head": (8, 0, 0), "arm": (-40, 0, 0),
                    "lantern": (30, 25, 150), "lantern_free": True, "drape": (10, 0, 0), "bright": -0.3},
                   {"body": (95, 30, 70), "carry": True, "head": (6, 0, 0), "arm": (-30, 0, 0),
                    "lantern": (55, 30, 170), "lantern_free": True, "drape": (6, 0, 0), "bright": -0.4},
                   {"body": (100, 22, 80), "carry": True, "squash": 0.06, "spread": 0.03,
                    "head": (-4, 0, 0), "arm": (-20, 0, 0), "lantern": (60, 32, 170), "lantern_free": True, "bright": -0.5},
                   {"body": (100, 18, 78), "carry": True, "spread": 0.02, "head": (-2, 0, 0),
                    "arm": (-22, 0, 0), "lantern": (60, 32, 170), "lantern_free": True, "bright": -0.75},
                   {"body": (100, 18, 78), "carry": True, "arm": (-22, 0, 0),
                    "lantern": (60, 32, 170), "lantern_free": True, "bright": -0.85}]
            out.append(seq[i])
        else:
            # run: contact (dip) / passing (high); legs stride; drape, head and lantern overlap late
            bob = -10 * abs(s1) + 5 * (abs(s1) < 0.2)
            out.append({"body": (0, bob, -5),
                        "leg_l": (17 * s1, 4 * s1, -8 * max(0, s1) + bob),
                        "leg_r": (-17 * s1, -4 * s1, -8 * max(0, -s1) + bob),
                        "arm": (5 * math.sin(t + math.pi), 0, 0),
                        "head": (2 * math.sin(2 * t - 1.0), 0, 2 * math.sin(2 * t - 0.8)),
                        "drape": (6 + 4 * math.sin(2 * t - 1.6), 0, 0),
                        "lantern": (12 * math.sin(t - math.pi * 0.75), 0, 0)})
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
