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
PAD = 230  # default transparent margin; a rig may set anim.pad
# Rig "anim" options (all optional except layers/pivots/back/front/clips):
#   hem_y {layer: y}: back layer; above y the body keeps its own pixels over the layer top
#   clear_rects {layer: [[x0, y0, x1, y1], ...]}: inside these the cut area has nothing behind it,
#       so it becomes transparent instead of inpainted
#   erode [layer]: shrink 1 px and drop blue fringe pixels
#   carried {layer: {"by": layer, "point": joint}}: layer rides on that joint of another layer
#   bright_layer: layer that pose "bright" lightens or dims; "free" pose key detaches carried
#   prefix: file prefix (chr, enm); poses: which pose set to use (default: rig name)


def poly_mask(size: tuple[int, int], pts: list) -> Image.Image:
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).polygon([(x + PAD, y + PAD) for x, y in pts], fill=255)
    return m


def layer_mask(size: tuple[int, int], spec) -> Image.Image:
    """A layer is a polygon, or {"poly": [...], "within": [x0, y0, x1, y1]} (polygon cut to a box,
    used to split one part into segments)."""
    if isinstance(spec, list):
        return poly_mask(size, spec)
    m = poly_mask(size, spec["poly"])
    x0, y0, x1, y1 = spec["within"]
    box = Image.new("L", size, 0)
    ImageDraw.Draw(box).rectangle([x0 + PAD, y0 + PAD, x1 + PAD - 1, y1 + PAD - 1], fill=255)
    return Image.fromarray(np.minimum(np.asarray(m), np.asarray(box)))


def split(ref: Image.Image, anim: dict) -> tuple[Image.Image, dict]:
    """Body = reference minus moving layers; returns (body, {name: layer}). Areas under front
    layers are inpainted, areas under back layers cleared (below their hem), clear_rects cut."""
    from PIL import ImageFilter
    from scipy.ndimage import minimum_filter
    layers = anim["layers"]
    back = set(anim["back"])
    hem = anim.get("hem_y", {})
    rects = anim.get("clear_rects", {})
    rows = np.arange(ref.height)[:, None]
    cols = np.arange(ref.width)[None, :]
    rgb = np.asarray(ref)[:, :, :3].astype(int)
    out = {}
    hole = np.zeros((ref.height, ref.width), bool)
    cl = np.zeros_like(hole)
    ring = np.zeros_like(hole)
    for name, pts in layers.items():
        m = layer_mask(ref.size, pts)
        band = np.asarray(m) > 0
        poly = poly_mask(ref.size, pts["poly"] if isinstance(pts, dict) else pts)
        if name in back:  # soft edge so the cut never reads as a line
            poly = poly.filter(ImageFilter.GaussianBlur(1.5))
        elif anim.get("feather"):  # front layers fade into the body instead of a hard cut
            poly = poly.filter(ImageFilter.GaussianBlur(anim["feather"]))
        # segment boundaries stay hard (feathering them would open a gap at the joint)
        m = Image.fromarray(np.where(band | (not isinstance(pts, dict)), np.asarray(poly), 0).astype(np.uint8))
        if isinstance(pts, dict):
            m = Image.fromarray(np.minimum(np.asarray(poly), np.asarray(layer_mask(ref.size, {"poly": [[-PAD, -PAD], [99999, -PAD], [99999, 99999], [-PAD, 99999]], "within": pts["within"]}))))
        a = np.minimum(np.asarray(ref.getchannel("A")), np.asarray(m))
        if name in anim.get("erode", []):
            a = minimum_filter(a, size=3)
            a = np.where((rgb[:, :, 2] > rgb[:, :, 0] + 8) & (rgb[:, :, 2] >= rgb[:, :, 1]), 0, a).astype(np.uint8)
        layer = ref.copy()
        layer.putalpha(Image.fromarray(a))
        out[name] = layer
        if name in back:
            below = band & (rows >= hem[name] + PAD) if name in hem else band
            cl |= below
        else:
            hole |= band
            if name in anim.get("ceiling_layers", []):
                ring |= band
        for x0, y0, x1, y1 in rects.get(name, []):
            cl |= band & (cols >= x0 + PAD) & (cols < x1 + PAD) & (rows >= y0 + PAD) & (rows < y1 + PAD)
    rgba = np.asarray(ref).astype(np.float64) / 255
    h = hole & (rgba[:, :, 3] > 0.5) & ~cl
    body = rgba.copy()
    if h.any():
        ys, xs = np.nonzero(h)
        y0, y1, x0, x1 = ys.min() - 8, ys.max() + 9, xs.min() - 8, xs.max() + 9
        body[y0:y1, x0:x1, :3] = inpaint_biharmonic(rgba[y0:y1, x0:x1, :3], h[y0:y1, x0:x1], channel_axis=-1)
        floor = anim.get("fill_floor")  # fills never darker than the body tone (no ink smudges)
        if floor:
            f = body[:, :, :3]
            lum = f.mean(axis=2, keepdims=True)
            body[:, :, :3] = np.where(h[:, :, None] & (lum < floor / 255), f + (floor / 255 - lum), f)
    ceil = anim.get("fill_ceiling")  # no pale outline fringe left on the body around these cuts
    if ceil and ring.any():
        from scipy.ndimage import binary_dilation
        near = binary_dilation(ring, iterations=14)
        f = body[:, :, :3]
        lum = f.mean(axis=2, keepdims=True)
        body[:, :, :3] = np.where(near[:, :, None] & (lum > ceil / 255), f * (ceil / 255) / np.maximum(lum, 1e-6), f)
    body[cl, 3] = 0  # layers drawn behind the body, or with nothing behind them, leave a clean hole
    img = Image.fromarray((body * 255).astype(np.uint8), "RGBA")
    if anim.get("despeck_body"):  # remove ink slivers the cuts left floating
        img = despeck(img, anim["despeck_body"])
    return img, out


def moved(layer: Image.Image, pivot: tuple, deg: float, dx: float, dy: float) -> Image.Image:
    px, py = pivot[0] + PAD, pivot[1] + PAD
    return layer.rotate(deg, resample=Image.BICUBIC, center=(px, py),
                        translate=(dx, dy))


def bend(layer: Image.Image, pivot: tuple, deg: float, reach: float) -> Image.Image:
    """Curl a layer: each pixel turns about the pivot by deg * (distance / reach), capped at deg,
    so a tail bends smoothly along its length instead of swinging as a board."""
    from scipy.ndimage import map_coordinates
    a = np.asarray(layer).astype(np.float32)
    h, w = a.shape[:2]
    px, py = pivot[0] + PAD, pivot[1] + PAD
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    dx, dy = xx - px, yy - py
    ang = np.radians(deg) * np.clip(np.hypot(dx, dy) / reach, 0, 1)
    c, s_ = np.cos(ang), np.sin(ang)
    sx = px + dx * c - dy * s_  # inverse of a counter-clockwise turn (PIL convention)
    sy = py + dx * s_ + dy * c
    out = np.stack([map_coordinates(a[:, :, k], [sy, sx], order=1, mode="constant") for k in range(4)], axis=2)
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")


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
    root = rig["anim"].get("root", "pelvis")
    bx, by, lean = pose.get("body", (0, 0, 0))
    carry = pose.get("carry", False)

    parents = rig["anim"].get("parent", {})

    def chain(img, name):
        """Own rotation about its pivot, then each parent's (a shin follows its thigh)."""
        b = pose.get(name + "_bend")
        if b:
            img = bend(img, j[piv[name]], b, rig["anim"]["bend_reach"][name])
        n = name
        while n:
            deg, dx, dy = pose.get(n, (0, 0, 0))
            if deg or dx or dy:
                img = moved(img, j[piv[n]], deg, dx, dy)
            n = parents.get(n)
        return img

    def place(img, name):
        return moved(chain(img, name), j[root], lean, bx, by)

    canvas = Image.new("RGBA", body.size, (0, 0, 0, 0))
    for name in rig["anim"]["back"]:
        img = chain(layers[name], name)
        canvas.alpha_composite(moved(img, j[root], lean, bx, by) if carry else img)
    canvas.alpha_composite(moved(body, j[root], lean, bx, by))
    for name in rig["anim"]["front"]:
        carried = rig["anim"].get("carried", {}).get(name)
        if carried:
            carrier, pt = carried["by"], carried["point"]
            a_deg, a_dx, a_dy = pose.get(carrier, (0, 0, 0))
            hand = rot_point(j[pt], j[piv[carrier]], a_deg)
            ox, oy = hand[0] - j[pt][0] + a_dx, hand[1] - j[pt][1] + a_dy
            deg, dx, dy = pose.get("lantern", (0, 0, 0))
            img = moved(layers[name], j[piv[name]], deg, dx + ox, dy + oy)
            img = brighten(img, pose.get("bright", 0.0))
            if pose.get("free"):  # dropped: no longer carried by hand or body
                canvas.alpha_composite(brighten(moved(layers[name], j[piv[name]], deg, dx, dy),
                                                pose.get("bright", 0.0)))
            else:
                canvas.alpha_composite(moved(img, j[root], lean, bx, by))
        else:
            canvas.alpha_composite(place(layers[name], name))
    # squash / spread of the whole figure about the ground point under the pelvis
    sq, sp = pose.get("squash", 0.0), pose.get("spread", 0.0)
    if sq or sp:
        gx = j[root][0] + PAD + bx
        gy = max(j[f][1] for f in rig["anim"].get("feet", ["foot_l", "foot_r"])) + PAD + by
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
        red = (arr[:, :, 0] > arr[:, :, 1] + 60)  # the eyes keep their red
        k = (flash * inner * ~red * np.clip((lum - 40) / 40, 0, 1))[:, :, None]  # ink stays black
        arr[:, :, :3] = arr[:, :, :3] * (1 - k) + np.array([250, 247, 239]) * k
        canvas = Image.fromarray(arr.astype(np.uint8), "RGBA")
    fade = pose.get("alpha", 1.0)
    if fade < 1:
        canvas.putalpha(canvas.getchannel("A").point(lambda v: int(v * fade)))
    arr = np.asarray(canvas).copy()  # no blue on the hero (bible): drop blue-dominant specks
    c = arr[:, :, :3].astype(int)
    blue = (c[:, :, 2] > c[:, :, 0] + 20) & (c[:, :, 2] > c[:, :, 1] + 10)
    if rig["anim"].get("keep_purple"):  # opt-in: purple accents (red well above green) are kept
        blue &= ~(c[:, :, 0] > c[:, :, 1] + 30)
    arr[blue, 3] = 0
    out = despeck(Image.fromarray(arr, "RGBA"), rig["anim"].get("despeck_frame", 400))
    ground = rig["anim"].get("ground")  # pin the lowest point to one floor line (reference px)
    if ground is not None:
        a = np.asarray(out)
        rows = np.nonzero((a[:, :, 3] > 40).any(axis=1))[0]
        if len(rows):
            dy = ground + PAD - int(rows.max())
            out = Image.fromarray(np.roll(a, dy, axis=0), "RGBA")
    return out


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


def hero_poses(anim: str, n: int) -> list[dict]:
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
                    "lantern": (15, 20, 60), "free": True, "drape": (6, 0, 0), "leg_l": (22, 0, 0),
                    "leg_r": (-22, 0, 0), "bright": -0.2},
                   {"body": (50, 30, 35), "carry": True, "head": (8, 0, 0), "arm": (-40, 0, 0),
                    "lantern": (30, 25, 150), "free": True, "drape": (10, 0, 0), "bright": -0.3},
                   {"body": (95, 30, 70), "carry": True, "head": (6, 0, 0), "arm": (-30, 0, 0),
                    "lantern": (55, 30, 170), "free": True, "drape": (6, 0, 0), "bright": -0.4},
                   {"body": (100, 22, 80), "carry": True, "squash": 0.06, "spread": 0.03,
                    "head": (-4, 0, 0), "arm": (-20, 0, 0), "lantern": (60, 32, 170), "free": True, "bright": -0.5},
                   {"body": (100, 18, 78), "carry": True, "spread": 0.02, "head": (-2, 0, 0),
                    "arm": (-22, 0, 0), "lantern": (60, 32, 170), "free": True, "bright": -0.75},
                   {"body": (100, 18, 78), "carry": True, "arm": (-22, 0, 0),
                    "lantern": (60, 32, 170), "free": True, "bright": -0.85}]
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


def speedster_poses(anim: str, n: int) -> list[dict]:
    """Quadruped gallop: crouch-spring on an arc, near/far legs out of phase, head and tail lag."""
    out = []
    for i in range(n):
        t = 2 * math.pi * i / n
        s1 = math.sin(t)
        if anim == "run":
            c1 = math.cos(t)
            out.append({"body": (0, -5 * s1, -3 * c1), "carry": True,
                        "squash": 0.05 * max(0.0, -s1) - 0.02 * max(0.0, s1),
                        "leg_front_near": (22 * s1, 0, 0), "leg_front_far": (22 * math.sin(t - 0.7), 0, 0),
                        "leg_back_near": (-22 * s1, 0, 0), "leg_back_far": (-22 * math.sin(t - 0.7), 0, 0),
                        "shin_front_near": (-24 * max(0.0, -c1), 0, 0),
                        "shin_back_near": (24 * max(0.0, c1), 0, 0),
                        "head": (3 * math.sin(t - 1.2), 0, 3 * math.sin(t - 1.0)),
                        "tail": (5 * math.sin(t - 1.2), 0, 0), "tail_bend": 14 * math.sin(t - 2.4)})
        elif anim == "hit":
            out.append([{"body": (-14, 0, 5), "head": (5, 0, 0), "tail": (10, 0, 0), "flash": 0.4,
                         "squash": 0.06, "carry": True},
                        {"body": (-6, 0, 2), "head": (2, 0, 0), "tail": (-5, 0, 0), "carry": True}][i])
        else:  # death: recoil, buckle, legs fold and it drops, impact, settle, rest (game fades)
            def fold(k: float) -> dict:
                return {"leg_front_near": (-k, 0, 0), "leg_front_far": (-k * 0.9, 0, 0),
                        "shin_front_near": (-k * 0.25, 0, 0), "shin_back_near": (k * 0.25, 0, 0),
                        "tail_bend": -k * 0.3,
                        "leg_back_near": (k * 0.8, 0, 0), "leg_back_far": (k * 0.9, 0, 0)}
            seq = [({"body": (-10, 0, 6), "head": (6, 0, 0), "tail": (10, 0, 0), "flash": 0.5}, 0),
                   ({"body": (-6, 35, -4), "squash": 0.08, "head": (-6, 0, 0), "tail": (14, 0, 0)}, 20),
                   ({"body": (-2, 85, -8), "squash": 0.1, "head": (-12, 0, 0), "tail": (10, 0, 0)}, 45),
                   ({"body": (0, 140, -9), "squash": 0.16, "spread": 0.07, "head": (-16, 0, 0),
                     "tail": (-6, 0, 0)}, 62),
                   ({"body": (0, 148, -12), "squash": 0.12, "spread": 0.05, "head": (-14, 0, 0),
                     "tail": (-18, 0, 0)}, 70),
                   ({"body": (0, 155, -14), "squash": 0.14, "spread": 0.05, "head": (-26, 0, 0),
                     "tail": (-30, 0, 0)}, 80)]
            p, k = seq[i]
            p.update(fold(k))
            p["carry"] = True
            out.append(p)
    return out


def chaser_poses(anim: str, n: int) -> list[dict]:
    """Hunched lurch: heavy forward lean, bob on each step, claws swing on arcs opposite the legs."""
    out = []
    for i in range(n):
        t = 2 * math.pi * i / n
        s1, c1 = math.sin(t), math.cos(t)
        if anim == "move":
            out.append({"body": (0, -10 * abs(c1), -3 + 2 * s1), "carry": True,
                        "squash": 0.04 * (1 - abs(c1)) - 0.02 * abs(c1),
                        "leg_r": (20 * s1, 0, 0), "leg_l": (-20 * s1, 0, 0),
                        "arm_r": (-14 * math.sin(t - 0.5), 0, 0), "arm_l": (12 * math.sin(t - 0.5), 0, 0),
                        "head": (3 * math.sin(2 * t - 1.0), 0, 2 * math.sin(2 * t - 1.0))})
        elif anim == "hit":
            out.append([{"body": (-16, 0, 6), "head": (8, 0, 0), "arm_r": (10, 0, 0), "arm_l": (-8, 0, 0),
                         "flash": 0.25, "squash": 0.06, "carry": True},
                        {"body": (-7, 0, 2), "head": (3, 0, 0), "arm_r": (4, 0, 0), "carry": True}][i])
        else:  # death: jolt back, knees give, pitches forward with the head lagging, lands flat, settles
            seq = [{"body": (-12, 0, 8), "head": (10, 0, 0), "arm_r": (18, 0, 0), "arm_l": (-14, 0, 0),
                    "flash": 0.25},
                   {"body": (-4, 0, 0), "squash": 0.1, "head": (4, 0, 0), "arm_r": (-6, 0, 0),
                    "arm_l": (8, 0, 0), "leg_r": (30, 0, 0), "leg_l": (-20, 0, 0)},
                   {"body": (20, 0, -35), "squash": 0.06, "head": (16, 0, 0), "arm_r": (25, 0, 0),
                    "arm_l": (20, 0, 0), "leg_r": (35, 0, 0), "leg_l": (5, 0, 0)},
                   {"body": (50, 0, -70), "squash": 0.08, "spread": 0.05, "head": (30, 0, 0),
                    "arm_r": (50, 0, 0), "arm_l": (20, 0, 0), "leg_r": (30, 0, 0), "leg_l": (10, 0, 0)},
                   {"body": (60, 0, -82), "head": (36, 0, 0),
                    "arm_r": (62, 0, 0), "arm_l": (22, 0, 0), "leg_r": (22, 0, 0), "leg_l": (12, 0, 0)},
                   {"body": (62, 0, -86), "squash": 0.1, "spread": 0.05, "head": (26, 0, 0),
                    "arm_r": (74, 0, 0), "arm_l": (24, 0, 0), "leg_r": (15, 0, 0), "leg_l": (8, 0, 0)}]
            p = seq[i]
            p["carry"] = True
            out.append(p)
    return out


def runner_poses(anim: str, n: int) -> list[dict]:
    """Sprinting skeleton: big stride, arms pump opposite the legs, scarf trails 2 frames behind."""
    out = []
    lag = 2 * 2 * math.pi / 8  # scarf follows the body two run frames late
    for i in range(n):
        t = 2 * math.pi * i / n
        s1, c1 = math.sin(t), math.cos(t)
        if anim == "run":
            # legs swap: at t=0 near leg forward, at t=pi far leg forward; arms pump opposite
            ca = math.cos(t - 0.4)
            out.append({"body": (0, -12 * abs(s1), -4 + 2 * abs(c1)), "carry": True,
                        "squash": 0.04 * (1 - abs(s1)) - 0.02 * abs(s1),
                        "leg_f": (-48 + 33 * c1, 0, 0), "leg_b": (55 - 40 * c1, 0, 0),
                        "arm_f": (-45 * (1 - ca), 0, 0), "arm_b": (30 * (1 - ca), 0, 0),
                        "head": (2 * math.sin(2 * t - 1.0), 0, 2 * math.sin(2 * t - 1.0)),
                        "scarf": (-6 * math.sin(2 * (t - lag)), 0, 0)})
        elif anim == "hit":
            out.append([{"body": (-18, 0, 18), "head": (15, 0, 0), "arm_f": (20, 0, 0), "arm_b": (-12, 0, 0),
                         "scarf": (-14, 0, 0), "flash": 0.5, "squash": 0.1, "spread": 0.1, "carry": True},
                        {"body": (-8, 0, 8), "head": (6, 0, 0), "arm_f": (8, 0, 0), "scarf": (-6, 0, 0),
                         "squash": 0.04, "spread": 0.04, "carry": True}][i])
        else:  # death: jolt, then bones fly apart on arcs and land scattered on the floor
            k = [0.0, 0.3, 0.6, 0.85, 1.0, 1.0][i]

            def fly(deg: float, dx: float, dy: float, lift: float) -> tuple:
                return (deg * k, dx * k, dy * k - lift * math.sin(math.pi * k))
            p = {"body": (10 * k, 225 * k - 30 * math.sin(math.pi * k), -50 * k + 8 * (i == 0)),
                 "flash": 0.5 * (i == 0), "squash": 0.08 * (i == 4) + 0.04 * (i == 5),
                 "head": fly(30, 200, -53 - 25 * (i == 4), 140), "arm_f": fly(-80, 180, -419, 100),
                 "arm_b": fly(70, -230, 310, 90), "leg_f": fly(45, 120, 260, 40),
                 "leg_b": fly(25, -110, 75, 40), "scarf": fly(25 + 22 * (i >= 4), -140, 260 - 105 * (i >= 4), 70)}
            out.append(p)
    return out


def tank_poses(anim: str, n: int) -> list[dict]:
    """Heavy golem stomp: body drops on each footfall, legs lift little, shield and gauntlet sway late."""
    out = []
    for i in range(n):
        t = 2 * math.pi * i / n
        s1, c1 = math.sin(t), math.cos(t)
        if anim == "walk":
            lift = max(0.0, s1)  # near (right) leg lifts in the first half, far leg in the second
            out.append({"body": (0, 0, 2 * s1), "carry": True,
                        "squash": 0.05 * abs(c1) ** 3 - 0.015 * abs(s1), "spread": 0.025 * abs(c1) ** 3,
                        "leg_r": (-6 * s1, 0, -14 * lift), "leg_l": (-6 * s1, 0, -14 * max(0.0, -s1)),
                        "shield": (3 * math.sin(t - 1.05), 0, 0), "arm_r": (-5 * math.sin(t - 1.05), 0, 0),
                        "head": (1.5 * math.sin(2 * t - 1.0), 0, 0)})
        elif anim == "hit":
            out.append([{"body": (-5, 0, 3), "head": (4, 0, 0), "shield": (-4, 0, 0), "arm_r": (6, 0, 0),
                         "flash": 0.25, "squash": 0.1, "spread": 0.06, "carry": True},
                        {"body": (-2, 0, 1), "head": (2, 0, 0), "arm_r": (3, 0, 0),
                         "squash": 0.04, "spread": 0.02, "carry": True},
                        {"body": (0, 0, 0), "squash": -0.015, "carry": True}][i])
        else:  # death: jolt, sags, knees buckle, topples to its gauntlet side, slams, settles
            seq = [{"body": (6, 0, 4), "head": (5, 0, 0), "shield": (-5, 0, 0), "arm_r": (8, 0, 0), "flash": 0.25},
                   {"body": (4, 0, 2), "squash": 0.06, "head": (-4, 0, 0), "shield": (6, 0, 0), "arm_r": (-6, 0, 0)},
                   {"body": (0, 0, -6), "squash": 0.14, "spread": 0.04, "head": (-8, 0, 0), "shield": (10, 0, 0),
                    "arm_r": (-10, 0, 0), "leg_r": (6, 0, 0), "leg_l": (-6, 0, 0)},
                   {"body": (20, 0, -30), "squash": 0.1, "head": (-10, 0, 0), "shield": (12, 0, 0),
                    "arm_r": (-12, 0, 0), "leg_r": (12, 0, 0), "leg_l": (-4, 0, 0)},
                   {"body": (45, 0, -58), "squash": 0.06, "head": (-8, 0, 0), "shield": (6, 0, 0),
                    "arm_r": (-16, 0, 0), "leg_r": (16, 0, 0), "leg_l": (0, 0, 0)},
                   {"body": (65, 0, -80), "squash": 0.04, "head": (-6, 0, 0), "shield": (0, 0, 0),
                    "arm_r": (-30, 0, 0), "leg_r": (14, 0, 0), "leg_l": (4, 0, 0)},
                   {"body": (70, 0, -90), "squash": 0.1, "spread": 0.04, "head": (-4, 0, 0), "shield": (-4, 0, 0),
                    "arm_r": (-45, 0, 0), "leg_r": (12, 0, 0), "leg_l": (6, 0, 0)},
                   {"body": (70, 0, -90), "squash": 0.07, "spread": 0.03, "head": (-6, 0, 0), "shield": (-3, 0, 0),
                    "arm_r": (-48, 0, 0), "leg_r": (12, 0, 0), "leg_l": (6, 0, 0)}]
            p = seq[i]
            p["carry"] = True
            out.append(p)
    return out


def elite_poses(anim: str, n: int) -> list[dict]:
    """Horned spear knight: upright heavy walk with the cape lagging; telegraph draws the spear
    back and up while the body coils; attack lunges the level spear to screen-right, then recovers."""
    out = []
    lag = 2 * math.pi / 6  # cape follows the body one walk frame late
    for i in range(n):
        t = 2 * math.pi * i / n
        s1, c1 = math.sin(t), math.cos(t)
        if anim == "walk":
            out.append({"body": (2 * s1, -6 * abs(s1), 1.5 * s1), "carry": True,
                        "squash": 0.02 * (1 - abs(s1)),
                        "leg_b": (6 * s1, 0, -14 * max(0.0, s1)), "leg_f": (6 * s1, 0, -14 * max(0.0, -s1)),
                        "spear": (-2 * math.sin(t - 0.6), 0, 3 * math.sin(t - 0.6)),
                        "head": (1.5 * math.sin(t - 0.8), 0, 0),
                        "cape": (-4 * math.sin(t - lag), 0, 0)})
        elif anim == "telegraph":  # spear drawn back and raised, body coils back, hold on the last
            k = [0.4, 0.8, 1.0, 1.0][i]
            out.append({"body": (-18 * k - 4 * (i == 3), 6 * k, 10 * k + 2 * (i == 3)), "carry": True,
                        "squash": 0.08 * k + 0.02 * (i == 3), "spread": 0.03 * k,
                        "spear": (38 * k, -30 * k, -70 * k), "head": (-5 * k, 0, 0),
                        "cape": (6 * k, 0, 0), "leg_f": (5 * k, 0, 0), "leg_b": (-4 * k, 0, 0)})
        elif anim == "attack":  # lunge: spear level and driven forward, body leans in; recover
            seq = [(0.9, 0.7), (1.0, 1.15), (0.55, 0.45), (0.2, 0.15)]
            k, r = seq[i]
            out.append({"body": (70 * r, 0, -11 * r), "carry": True, "spread": 0.03 * r * (i < 2),
                        "spear": (-88 * k, 120 * r + 10 * (i == 0), 40 * k), "head": (-3 * r, 0, 0),
                        "cape": (12 * r, 0, 0), "leg_f": (-10 * r, 0, 0), "leg_b": (8 * r, 0, 0)})
        elif anim == "hit":
            out.append([{"body": (-22, 0, 10), "head": (10, 0, 0), "spear": (12, 0, 0), "cape": (8, 0, 0),
                         "flash": 0.45, "squash": 0.08, "spread": 0.06, "carry": True},
                        {"body": (-9, 0, 4), "head": (4, 0, 0), "spear": (5, 0, 0), "squash": 0.03,
                         "carry": True}][i])
        else:  # death: jolt, spear drops flat, knees buckle, armor slumps to the floor, settles
            k = [0.0, 0.15, 0.35, 0.6, 0.85, 1.0, 1.0, 1.0][i]
            out.append({"body": (-30 * k, 0, 4 * k), "carry": True,
                        "squash": 0.42 * k + 0.04 * (i == 5) - 0.02 * (i == 6), "spread": 0.12 * k,
                        "head": (14 * k + 8 * (i == 0), 0, 40 * k), "cape": (14 * k, 0, 0),
                        "spear": (88 * k + 10 * (i == 0), 260 * k, 300 * k),
                        "leg_b": (-12 * k, 0, 0), "leg_f": (12 * k, 0, 0), "flash": 0.35 * (i == 0)})
    return out


def boss_poses(anim: str, n: int) -> list[dict]:
    """Corrupted warlord: every frame is a Codex redraw (rig 'redraw' entries), so the rig frame is
    only the registration canvas (figure centre and floor line) the redraw is fitted onto."""
    return [{} for _ in range(n)]


POSES = {"hero": hero_poses, "speedster": speedster_poses, "chaser": chaser_poses, "runner": runner_poses,
         "elite": elite_poses, "tank": tank_poses, "boss": boss_poses}


def main(rig_path: str, out_dir: str) -> None:
    global PAD
    rig = json.load(open(rig_path))
    PAD = rig["anim"].get("pad", PAD)
    src = Image.open(rig["reference"]).convert("RGBA")
    ref = Image.new("RGBA", (src.width + 2 * PAD, src.height + 2 * PAD), (0, 0, 0, 0))
    ref.alpha_composite(src, (PAD, PAD))
    body, layers = split(ref, rig["anim"])
    os.makedirs(out_dir, exist_ok=True)
    name = rig["name"]
    pre = rig["anim"].get("prefix", "chr")
    for anim, spec in rig["anim"]["clips"].items():
        pose_fn = POSES[rig["anim"].get("poses", name)]
        frames = [frame(body, layers, rig, p) for p in pose_fn(anim, spec["frames"])]
        for k, (raw, scale, squash, *anchor) in spec.get("redraw", {}).items():  # D-073 redraws by Codex
            from fit_redraw import fit
            floor = rig["anim"]["ground"] + PAD + 1
            frames[int(k)] = fit(raw, frames[int(k)], scale, floor, squash, *anchor)
        for i, f in enumerate(frames):
            f.save(os.path.join(out_dir, f"{pre}_{name}_{anim}_{i:02d}.png"))
        sheet = Image.new("RGBA", (ref.width * len(frames), ref.height), (0, 0, 0, 0))
        for i, f in enumerate(frames):
            sheet.alpha_composite(f, (i * ref.width, 0))
        sheet.save(os.path.join(out_dir, f"{pre}_{name}_{anim}_sheet.png"))
        prev = []
        for f in frames:
            g = Image.new("RGBA", ref.size, GROUND)
            g.alpha_composite(f)
            prev.append(g.convert("RGB").resize((ref.width // 2, ref.height // 2), Image.LANCZOS))
        prev[0].save(os.path.join(out_dir, f"{pre}_{name}_{anim}_preview.gif"), save_all=True,
                     append_images=prev[1:], duration=round(1000 / spec["fps"]), loop=0)
        print(anim, len(frames), "frames")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
