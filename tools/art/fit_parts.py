"""Fit a character's parts onto its stickman (D-074) and render the result next to the reference.

Usage: python3 -I tools/art/fit_parts.py tools/art/rigs/<name>.json <parts_dir> <out.png>
Boned parts: scaled so their anchor span equals the bone length, rotated to the bone angle and
pinned at the pivot joint. Parts with a box: scaled to the box width at its top-left. Optional "girth" widens a
boned part across its bone (keeps the bone length).
"""
import json
import math
import os
import sys

from PIL import Image

BG = (44, 51, 43, 255)


def place(canvas: Image.Image, part: Image.Image, spec: dict, joints: dict) -> None:
    if "box" in spec:
        x0, y0, w = spec["box"]
        s = w / part.width
        p = part.resize((round(part.width * s), round(part.height * s)), Image.LANCZOS)
        canvas.alpha_composite(p, (int(x0), int(y0)))
        return
    (u0, v0), (u1, v1) = spec["anchors"]
    a0 = (u0 * part.width, v0 * part.height)
    a1 = (u1 * part.width, v1 * part.height)
    j0, j1 = joints[spec["bone"][0]], joints[spec["bone"][1]]
    pivot = joints[spec["pivot"]]
    s = math.dist(j0, j1) / math.dist(a0, a1)
    ang = math.atan2(j1[1] - j0[1], j1[0] - j0[0]) - math.atan2(a1[1] - a0[1], a1[0] - a0[0])
    # girth: extra thickness across the bone (vertical parts widen, horizontal parts thicken)
    g = spec.get("girth", 1.0)
    vertical = abs(a1[1] - a0[1]) >= abs(a1[0] - a0[0])
    sx, sy = (s * g, s) if vertical else (s, s * g)
    p = part.resize((round(part.width * sx), round(part.height * sy)), Image.LANCZOS)
    ax, ay = a0[0] * sx, a0[1] * sy
    # rotate around the anchor: pad so the anchor is the centre, then rotate
    pad = int(math.hypot(p.width, p.height)) + 4
    big = Image.new("RGBA", (pad * 2, pad * 2), (0, 0, 0, 0))
    big.alpha_composite(p, (int(pad - ax), int(pad - ay)))
    big = big.rotate(-math.degrees(ang), resample=Image.BICUBIC)
    # pin the anchor to the bone start (the pivot joint for every boned part)
    del pivot
    canvas.alpha_composite(big, (int(j0[0] - pad), int(j0[1] - pad)))


def main(rig_path: str, parts_dir: str, out: str) -> None:
    rig = json.load(open(rig_path))
    ref = Image.open(rig["reference"]).convert("RGBA")
    fit = Image.new("RGBA", (ref.width + 200, ref.height + 200), BG)
    joints = {k: (x + 100, y + 100) for k, (x, y) in rig["joints"].items()}
    for name, spec in sorted(rig["parts"].items(), key=lambda kv: kv[1]["order"]):
        part = Image.open(os.path.join(parts_dir, f"chr_{rig['name']}_{name}.png")).convert("RGBA")
        if "box" in spec:
            spec = dict(spec, box=[spec["box"][0] + 100, spec["box"][1] + 100, spec["box"][2]])
        place(fit, part, spec, joints)
    side = Image.new("RGBA", (fit.width * 2, fit.height), BG)
    side.alpha_composite(ref, (100, 100))
    side.alpha_composite(fit, (fit.width, 0))
    side.save(out)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3])
